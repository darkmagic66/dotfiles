/**
 * md-log — mirror a session to a markdown file for comfortable reading.
 *
 * Port of the pi extension of the same name. Appends only reading-relevant
 * content:
 *   - user prompts
 *   - assistant text
 *   - skill activations (as a one-line note, not the whole SKILL.md)
 *   - `question` / `quiz` / `ask_user_question` Q&A
 *
 * Other tools (shell, read, write, edit, ...) are omitted.
 *
 * Commands:
 *   /md-log <filepath>  — link an existing markdown file and backfill history
 *   /md-unlog           — stop logging
 *
 * Append-only after the initial backfill (which overwrites the file, matching
 * the pi extension). Links are stored in plugin storage, keyed by session.
 */

import { Plugin } from "@opencode/plugin"
import { promises as fs } from "node:fs"
import * as path from "node:path"

const QA_TOOLS = new Set(["question", "quiz", "ask_user_question"])

/**
 * OpenCode loads one plugin instance per active location, and every instance
 * subscribes to the same server event stream. State shared through
 * `globalThis` makes claims and writes exactly-once across those instances.
 */
type SharedState = {
	links: Map<string, string | null>
	locks: Map<string, Promise<unknown>>
	seenEvents: Set<string>
	seenUser: Set<string>
	seenText: Set<string>
	skillWritten: Set<string>
	questionWritten: Set<string>
	answerWritten: Set<string>
	pendingAnswers: Set<string>
}

const SHARED = ((globalThis as any).__mdLogState ??= {}) as SharedState
// Fill in fields added by later versions: this object survives hot reloads.
SHARED.links ??= new Map()
SHARED.locks ??= new Map()
SHARED.seenEvents ??= new Set()
SHARED.seenUser ??= new Set()
SHARED.seenText ??= new Set()
SHARED.skillWritten ??= new Set()
SHARED.questionWritten ??= new Set()
SHARED.answerWritten ??= new Set()
SHARED.pendingAnswers ??= new Set()

function linkKey(sessionID: string): string {
	return `link:${sessionID}`
}

function claim(set: Set<string>, key: string, limit = 20_000): boolean {
	if (set.has(key)) return false
	set.add(key)
	if (set.size > limit) {
		const oldest = set.values().next().value
		if (oldest !== undefined) set.delete(oldest)
	}
	return true
}

function callout(type: string, title: string, bodyLines: string[]): string {
	const lines = [`> [!${type}] ${title}`]
	for (const line of bodyLines) lines.push(line.length === 0 ? ">" : `> ${line}`)
	return lines.join("\n")
}

function userBlock(text: string): string {
	return `> [!quote] YOU\n\n${text}`
}

function assistantBlock(text: string): string {
	return `> [!abstract] PI\n\n${text}`
}

function skillBlock(name: string): string {
	return `> [!note] SKILL loaded: ${name}`
}

function labels(options: unknown): string[] {
	if (!Array.isArray(options)) return []
	return options
		.map((option) => (typeof option === "string" ? option : String((option as any)?.label ?? "")))
		.filter((label) => label.length > 0)
}

/** Question callout(s) from either the native `question` tool or a pi-style quiz. */
function questionBlocks(input: any): string[] {
	if (!input || typeof input !== "object") return []

	// Native OpenCode `question` tool: one entry per header.
	if (Array.isArray(input.questions)) {
		return input.questions.map((question: any) => {
			const body: string[] = String(question?.question ?? "").split("\n")
			const options = labels(question?.options)
			if (options.length > 0) {
				body.push("")
				body.push(...options.map((label, index) => `${index + 1}. ${label}`))
			}
			return callout("question", String(question?.header ?? "Question"), body)
		})
	}

	// pi-style ask_user_question / quiz: one question per call.
	if (typeof input.question === "string") {
		const body: string[] = input.question.split("\n")
		const details = typeof input.details === "string" ? input.details.trim() : ""
		if (details) body.push("", ...details.split("\n"))
		const options = labels(input.options)
		if (options.length > 0) {
			body.push("")
			body.push(...options.map((label, index) => `${index + 1}. ${label}`))
		}
		const quiz = Array.isArray(input.correctIndices) || Array.isArray(input.answers)
		const title = input.header ? String(input.header) : quiz ? "Quiz" : "Question"
		return [callout("question", title, body)]
	}

	return []
}

function contentText(content: unknown): string {
	if (typeof content === "string") return content
	if (!Array.isArray(content)) return ""
	return content
		.map((item: any) => {
			if (item?.type === "text") return String(item.text ?? "")
			if (item?.type === "file") return `[file: ${item.name ?? item.uri}]`
			return ""
		})
		.filter((line) => line.length > 0)
		.join("\n")
}

/** Answer callout from a tool result: native question answers or a graded quiz. */
function answerBlock(input: any, result: { metadata?: any; content?: unknown; error?: any }): string {
	const metadata = result.metadata ?? {}
	if (result.error) {
		const message = String(result.error?.message ?? result.error)
		const cancelled = /cancel/i.test(message)
		return callout("warning", cancelled ? "Question — cancelled" : "Question — failed", [message])
	}

	// pi-style quiz / ask_user_question details (checked before the native
	// branch: a quiz's answers are objects, not label arrays).
	const status = metadata.status
	if (status === "cancelled") return callout("warning", "Quiz — cancelled", ["(user skipped)"])
	if (status === "unavailable") {
		return callout("warning", "Quiz — unavailable", [String(metadata.message ?? "")])
	}

	const graded = typeof metadata.correct === "boolean" || metadata.dontKnow === true
	if (graded) {
		const dontKnow = metadata.dontKnow === true
		const correct = metadata.correct === true
		const type = dontKnow ? "question" : correct ? "success" : "failure"
		const title = dontKnow
			? "Quiz — I don't know"
			: correct
				? "Quiz — correct ✓"
				: "Quiz — incorrect ✗"
		const body: string[] = []

		if (dontKnow) {
			body.push("Your answer: I don't know")
		} else {
			const answers: any[] = Array.isArray(metadata.answers) ? metadata.answers : []
			const selection = answers.map((answer) => `${answer.index}. ${answer.label}`).join(", ")
			body.push(`Your answer: ${selection || "(none)"}`)
		}

		const correctIndices: number[] = Array.isArray(metadata.correctIndices) ? metadata.correctIndices : []
		body.push(`Correct answer: ${correctIndices.join(", ")}`)

		if (metadata.note) {
			const noteLines = String(metadata.note).split("\n")
			body.push("", `Note: ${noteLines[0]}`)
			body.push(...noteLines.slice(1))
		}
		if (metadata.explanation) {
			body.push("", ...String(metadata.explanation).split("\n"))
		}
		return callout(type, title, body)
	}

	// Native OpenCode question: metadata.answers is string[][] (one array per question).
	if (Array.isArray(metadata.answers)) {
		const questions = Array.isArray(input?.questions) ? input.questions : []
		const body = metadata.answers.map((answer: unknown, index: number) => {
			const value = Array.isArray(answer) ? answer.join(", ") : String(answer ?? "")
			const header = questions[index]?.header
			const shown = value.length > 0 ? value : "(no answer)"
			return header ? `${header}: ${shown}` : shown
		})
		if (metadata.truncated) body.push("", "(answers truncated)")
		return callout("example", "Answer", body)
	}

	const text = contentText(result.content).trim()
	return callout("example", "Answer", text ? text.split("\n") : ["(no answer)"])
}

export default Plugin.define({
	id: "md-log",
	async setup(ctx) {
		const { links, locks, seenEvents, seenUser, seenText } = SHARED
		const { skillWritten, questionWritten, answerWritten, pendingAnswers } = SHARED

		async function getLink(sessionID: string): Promise<string | null> {
			if (links.has(sessionID)) return links.get(sessionID) ?? null
			const stored = await ctx.storage.get(linkKey(sessionID))
			const file = typeof stored === "string" ? stored : null
			links.set(sessionID, file)
			return file
		}

		function withLock<T>(file: string, run: () => Promise<T>): Promise<T> {
			const previous = locks.get(file) ?? Promise.resolve()
			const next = previous.then(run, run)
			locks.set(
				file,
				next.catch(() => {}),
			)
			return next
		}

		function append(file: string, block: string): Promise<void> {
			return withLock(file, async () => {
				let prefix = ""
				try {
					const stat = await fs.stat(file)
					if (stat.size > 0) prefix = "\n\n"
				} catch {
					// File was removed externally; treat it as empty.
				}
				await fs.appendFile(file, `${prefix}${block}\n`, "utf8")
			})
		}

		async function write(sessionID: string, block: string | null): Promise<void> {
			if (!block) return
			const file = await getLink(sessionID)
			if (!file) return
			try {
				await append(file, block)
			} catch (error) {
				console.error("[md-log] write failed:", error)
			}
		}

		async function backfill(sessionID: string, file: string): Promise<number> {
			const messages = ((await ctx.session.context({ sessionID })) as any[]).slice()
			messages.sort((a, b) => (a?.time?.created ?? 0) - (b?.time?.created ?? 0))

			const blocks: string[] = []
			for (const message of messages) {
				if (message?.type === "user") {
					const text = String(message.text ?? "").trim()
					if (text) blocks.push(userBlock(text))
					continue
				}
				if (message?.type === "skill") {
					blocks.push(skillBlock(String(message.name ?? message.skill ?? "unknown")))
					continue
				}
				if (message?.type !== "assistant") continue

				const textParts: string[] = []
				for (const part of message.content ?? []) {
					if (part?.type === "text" && String(part.text ?? "").trim()) {
						textParts.push(String(part.text).trim())
					}
				}
				if (textParts.length > 0) blocks.push(assistantBlock(textParts.join("\n\n")))

				for (const part of message.content ?? []) {
					if (part?.type !== "tool") continue
					if (part.name === "skill") {
						blocks.push(skillBlock(String(part.state?.input?.id ?? "unknown")))
						continue
					}
					if (!QA_TOOLS.has(part.name)) continue
					const state = part.state ?? {}
					const input = state.input ?? {}
					blocks.push(...questionBlocks(input))
					if (state.status === "completed" || state.status === "error") {
						blocks.push(
							answerBlock(input, {
								metadata: state.metadata,
								content: state.content,
								error: state.status === "error" ? state.error : undefined,
							}),
						)
					}
				}
			}

			if (blocks.length > 0) {
				await fs.writeFile(file, `${blocks.join("\n\n")}\n`, "utf8")
			}
			return blocks.length
		}

		/** A hook must never break the operation it observes. */
		async function safe(label: string, run: () => Promise<void>): Promise<void> {
			try {
				await run()
			} catch (error) {
				console.error(`[md-log] ${label} failed:`, error)
			}
		}

		await ctx.session.hook("prompt", (event) =>
			safe("prompt", async () => {
				const file = await getLink(event.sessionID)
				if (!file) return
				if (!claim(seenUser, String(event.messageID))) return
				const text = String(event.prompt.text ?? "").trim()
				if (text) await write(event.sessionID, userBlock(text))
			}),
		)

		await ctx.tool.hook("execute.before", (event) =>
			safe("execute.before", async () => {
				if (event.tool === "skill") {
					const file = await getLink(event.sessionID)
					if (!file) return
					if (!claim(skillWritten, String(event.id))) return
					const name = (event.input as any)?.id ?? "unknown"
					await write(event.sessionID, skillBlock(String(name)))
					return
				}
				if (!QA_TOOLS.has(event.tool)) return
				const file = await getLink(event.sessionID)
				if (!file) return
				const id = String(event.id)
				pendingAnswers.add(id)
				if (!claim(questionWritten, id)) return
				const blocks = questionBlocks(event.input)
				if (blocks.length === 0) {
					pendingAnswers.delete(id)
					return
				}
				await write(event.sessionID, blocks.join("\n\n"))
			}),
		)

		await ctx.tool.hook("execute.after", (event) =>
			safe("execute.after", async () => {
				if (!QA_TOOLS.has(event.tool)) return
				const file = await getLink(event.sessionID)
				if (!file) return
				const id = String(event.id)
				if (!claim(answerWritten, id)) return
				pendingAnswers.delete(id)
				if (event.status === "completed") {
					const result = event.result as any
					await write(
						event.sessionID,
						answerBlock(event.input, { metadata: result?.metadata, content: result?.content }),
					)
				} else {
					await write(event.sessionID, answerBlock(event.input, { error: event.error }))
				}
			}),
		)

		await ctx.command.transform((editor) => {
			editor.add({
				name: "md-log",
				description: "Mirror this session to a markdown file (backfills history)",
				execute: async ({ sessionID, prompt }) => {
					const filepath = String(prompt.text ?? "")
						.trim()
						.replace(/^\/md-log\b/, "")
						.trim()
					if (!filepath) throw new Error("Usage: /md-log <filepath>")

					const session = await ctx.session.get({ sessionID })
					const directory = session.location?.directory ?? ctx.location.directory
					const resolved = path.isAbsolute(filepath) ? filepath : path.resolve(directory, filepath)

					let stat
					try {
						stat = await fs.stat(resolved)
					} catch {
						throw new Error(`File does not exist: ${resolved}`)
					}
					if (!stat.isFile()) throw new Error(`Not a file: ${resolved}`)

					await ctx.storage.set(linkKey(sessionID), resolved)
					links.set(sessionID, resolved)
					await backfill(sessionID, resolved)
				},
			})

			editor.add({
				name: "md-unlog",
				description: "Stop mirroring this session to a markdown file",
				execute: async ({ sessionID }) => {
					const file = await getLink(sessionID)
					if (!file) throw new Error("No file linked")
					await ctx.storage.remove(linkKey(sessionID))
					links.set(sessionID, null)
				},
			})
		})

		// Live capture. Tool hooks above handle Q&A tools; the event fallback
		// below covers tools that do not run through execute hooks.
		const controller = new AbortController()
		void (async () => {
			const types = [
				"session.text.ended",
				"session.step.ended",
				"session.skill.activated",
				"session.tool.called",
				"session.tool.success",
				"session.tool.failed",
			] as const

			for await (const event of ctx.event.subscribe({ types, signal: controller.signal })) {
				try {
					const data = (event as any).data ?? {}
					const sessionID = String(data.sessionID ?? "")
					if (!sessionID || !(await getLink(sessionID))) continue
					// Every loaded instance receives every event; claim the event
					// itself so only one of them appends.
					if (!claim(seenEvents, String((event as any).id))) continue

					switch (event.type) {
						case "session.text.ended": {
							const key = `${data.assistantMessageID}:${data.ordinal}`
							if (!claim(seenText, key)) break
							const text = String(data.text ?? "").trim()
							if (text) await write(sessionID, assistantBlock(text))
							break
						}

						case "session.skill.activated": {
							await write(sessionID, skillBlock(String(data.name ?? data.id ?? "unknown")))
							break
						}

						// Reconcile tool-derived blocks from the completed message.
						// Some native tools (notably `skill`) skip execute hooks and
						// tool events, so this is the reliable capture point.
						case "session.step.ended": {
							const messageID = String(data.assistantMessageID ?? "")
							if (!messageID) break
							const message = (await ctx.session.message.get({ sessionID, messageID })) as any
							if (message?.type !== "assistant") break
							for (const part of message.content ?? []) {
								if (part?.type !== "tool") continue
								if (part.name === "skill") {
									if (claim(skillWritten, String(part.id))) {
										await write(sessionID, skillBlock(String(part.state?.input?.id ?? "unknown")))
									}
									continue
								}
								if (!QA_TOOLS.has(part.name)) continue
								const state = part.state ?? {}
								if (claim(questionWritten, String(part.id))) {
									const blocks = questionBlocks(state.input)
									if (blocks.length > 0) await write(sessionID, blocks.join("\n\n"))
								}
								if (
									(state.status === "completed" || state.status === "error") &&
									claim(answerWritten, String(part.id))
								) {
									await write(
										sessionID,
										answerBlock(state.input, {
											metadata: state.metadata,
											content: state.content,
											error: state.status === "error" ? state.error : undefined,
										}),
									)
								}
							}
							break
						}

						case "session.tool.called": {
							const id = String(data.id ?? "")
							if (!id) break
							if (claim(questionWritten, id)) {
								const blocks = questionBlocks(data.input)
								if (blocks.length === 0) {
									questionWritten.delete(id)
									break
								}
								pendingAnswers.add(id)
								await write(sessionID, blocks.join("\n\n"))
							} else {
								pendingAnswers.add(id)
							}
							break
						}

						case "session.tool.success":
						case "session.tool.failed": {
							const id = String(data.id ?? "")
							if (!id) break

							// The `skill` tool returns its SKILL.md as content; keep the
							// signal without the noise. (Its execute hooks are not
							// guaranteed to run, so capture it from the result too.)
							if (event.type === "session.tool.success") {
								const text = contentText(data.content).trimStart()
								const skill = /^<skill_content name="([^"]+)"/.exec(text)
								if (skill && claim(skillWritten, id)) {
									await write(sessionID, skillBlock(skill[1]))
									break
								}
							}

							if (!pendingAnswers.has(id) || !claim(answerWritten, id)) break
							pendingAnswers.delete(id)
							await write(
								sessionID,
								answerBlock(undefined, {
									metadata: data.metadata,
									content: data.content,
									error: event.type === "session.tool.failed" ? data.error : undefined,
								}),
							)
							break
						}
					}
				} catch (error) {
					console.error("[md-log] event failed:", error)
				}
			}
		})().catch((error) => {
			if (!controller.signal.aborted) console.error("[md-log] subscription failed:", error)
		})

		return () => controller.abort()
	},
})
