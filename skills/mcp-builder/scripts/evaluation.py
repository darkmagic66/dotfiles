#!/usr/bin/env python3
"""Evaluate MCP servers using test questions, driven by OpenCode.

Adapted from anthropics/skills mcp-builder (Apache 2.0) for OpenCode.
The Anthropic Messages-API agent loop was removed: each question runs
through `opencode run --format json`, and OpenCode performs the tool loop
against the MCP server under test using your configured model and
credentials.

The MCP server under test is injected through a temporary project
opencode.json (project configs merge with your global config), so nothing
in your real configuration is modified. The runner runs in that temporary
directory with external skills disabled for isolation.
"""

import argparse
import asyncio
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import traceback
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any

EVALUATION_PROMPT = """You are an AI assistant with access to tools.

When given a task, you MUST:
1. Use the available tools to complete the task
2. Provide summary of each step in your approach, wrapped in <summary> tags
3. Provide feedback on the tools provided, wrapped in <feedback> tags
4. Provide your final response, wrapped in <response> tags

Summary Requirements:
- In your <summary> tags, you must explain:
  - The steps you took to complete the task
  - Which tools you used, in what order, and why
  - The inputs you provided to each tool
  - The outputs you received from each tool
  - A summary for how you arrived at the response

Feedback Requirements:
- In your <feedback> tags, provide constructive feedback on the tools:
  - Comment on tool names: Are they clear and descriptive?
  - Comment on input parameters: Are they well-documented? Are required vs optional parameters clear?
  - Comment on descriptions: Do they accurately describe what the tool does?
  - Comment on any errors encountered during tool usage: Did the tool fail to execute? Did the tool return too many tokens?
  - Identify specific areas for improvement and explain WHY they would help
  - Be specific and actionable in your suggestions

Response Requirements:
- Your response should be concise and directly address what was asked
- Always wrap your final response in <response> tags
- If you cannot solve the task return <response>NOT_FOUND</response>
- For numeric responses, provide just the number
- For IDs, provide just the ID
- For names or text, provide the exact text requested
- Your response should go last"""

# Default eval model. Override with OPENCODE_EVAL_MODEL or --model.
# Must be in OpenCode's "provider/model" form (see: opencode models).
DEFAULT_MODEL = os.environ.get("OPENCODE_EVAL_MODEL", "opencode-go/glm-5.3-flash")

MCP_NAME = "eval_server"
CONFIG_SCHEMA = "https://opencode.ai/config.json"


def parse_evaluation_file(file_path: Path) -> list[dict[str, Any]]:
    """Parse XML evaluation file with qa_pair elements."""
    try:
        tree = ET.parse(file_path)
        root = tree.getroot()
        evaluations = []

        for qa_pair in root.findall(".//qa_pair"):
            question_elem = qa_pair.find("question")
            answer_elem = qa_pair.find("answer")

            if question_elem is not None and answer_elem is not None:
                evaluations.append({
                    "question": (question_elem.text or "").strip(),
                    "answer": (answer_elem.text or "").strip(),
                })

        return evaluations
    except Exception as e:
        print(f"Error parsing evaluation file {file_path}: {e}")
        return []


def extract_xml_content(text: str, tag: str) -> str | None:
    """Extract content from XML tags."""
    pattern = rf"<{tag}>(.*?)</{tag}>"
    matches = re.findall(pattern, text, re.DOTALL)
    return matches[-1].strip() if matches else None


def build_mcp_entry(args: argparse.Namespace) -> dict[str, Any]:
    """Build the OpenCode MCP config entry for the server under test."""
    if args.transport == "stdio":
        if not args.command:
            raise SystemExit("Error: stdio transport requires -c/--command")
        entry: dict[str, Any] = {"type": "local", "command": [args.command] + list(args.args or [])}
        if args.env:
            entry["environment"] = args.env
    else:
        if not args.url:
            raise SystemExit(f"Error: {args.transport} transport requires -u/--url")
        entry = {"type": "remote", "url": args.url}
        if args.headers:
            entry["headers"] = args.headers
    return entry


# Tool metrics shape kept from the original harness:
#   {tool_name: {"count": int, "errors": int, "durations": [seconds, ...]}}
# so num_tool_calls = sum(len(m["durations"])) still holds.


def parse_opencode_events(stdout: str) -> tuple[str, dict[str, dict[str, Any]]]:
    """Parse `opencode run --format json` event lines.

    Shapes observed in OpenCode (verified empirically):
      {"type": "tool_use", "part": {"type": "tool", "tool": "read",
        "state": {"status": "completed", "time": {"start": ms, "end": ms}, ...}, ...}}
      {"type": "text", "part": {"type": "text", "text": "...", ...}}
    Named defensively for other shapes: any part with "text" contributes
    text; any part with "tool" contributes tool metrics.
    """
    texts: list[str] = []
    metrics: dict[str, dict[str, Any]] = {}

    for line in stdout.splitlines():
        line = line.strip()
        if not line or not line.startswith("{"):
            continue
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue

        part = event.get("part") if isinstance(event.get("part"), dict) else {}

        if event.get("type") == "text" or part.get("type") == "text":
            body = part.get("text")
            if isinstance(body, str) and body.strip():
                texts.append(body)
            continue

        tool_name = part.get("tool")
        if tool_name:
            state = part.get("state") if isinstance(part.get("state"), dict) else {}
            slot = metrics.setdefault(tool_name, {"count": 0, "errors": 0, "durations": []})
            slot["count"] += 1
            status = state.get("status")
            if status == "error":
                slot["errors"] += 1
            timer = state.get("time") if isinstance(state.get("time"), dict) else {}
            start, end = timer.get("start"), timer.get("end")
            if isinstance(start, (int, float)) and isinstance(end, (int, float)):
                slot["durations"].append(round((end - start) / 1000, 3))

    return "\n\n".join(texts).strip(), metrics


def run_question(question: str, args: argparse.Namespace, workdir: Path) -> dict[str, Any]:
    """Run one eval question through `opencode run` in the sandbox project."""
    prompt = f"{EVALUATION_PROMPT}\n\nTask:\n{question}"
    cmd = [
        "opencode", "run", prompt,
        "--format", "json",
        "--model", args.model,
        "--auto",
        "--dir", str(workdir),
    ]
    env = os.environ.copy()
    # Keep the eval Hermetic-ish: no external skills/plugins leaking in.
    env["OPENCODE_DISABLE_EXTERNAL_SKILLS"] = "1"

    result: dict[str, Any] = {
        "text": "",
        "tool_metrics": {},
        "error": None,
        "events_path": str(workdir / "last-run-events.jsonl"),
    }
    start = time.time()
    try:
        proc = subprocess.run(
            cmd, env=env, capture_output=True, text=True,
            timeout=args.timeout,
        )
    except subprocess.TimeoutExpired:
        result["error"] = f"opencode run exceeded --timeout {args.timeout}s"
        return result
    result["duration"] = time.time() - start

    if proc.returncode != 0:
        tail = (proc.stderr or "")[-500:]
        result["error"] = f"opencode run exited {proc.returncode}: {tail}"
        return result

    # Keep the raw event stream next to the sandbox for post-mortems.
    try:
        (workdir / "last-run-events.jsonl").write_text(proc.stdout)
    except OSError:
        pass

    text, metrics = parse_opencode_events(proc.stdout)
    result["text"] = text
    result["tool_metrics"] = metrics
    return result


def preflight_connection(args: argparse.Namespace) -> list[dict[str, Any]] | None:
    """Optionally verify the server directly with the mcp package.

    Not required for the eval to run — OpenCode connects on its own. This
    preflight just fails fast (and lists the tool inventory) without
    spending model tokens when the server is broken. Needs `pip install mcp`.
    """
    try:
        from connections import create_connection  # type: ignore
    except Exception as exc:  # ImportError and friends
        print(f"⚠️  Direct preflight skipped ({getattr(exc, 'name', exc)}: {exc}).")
        print("    Install with `pip install mcp` to fail fast before spending tokens.")
        return None

    async def _run() -> list[dict[str, Any]]:
        connection = create_connection(
            transport=args.transport,
            command=args.command,
            args=args.args,
            env=args.env,
            url=args.url,
            headers=args.headers,
        )
        async with connection as session:
            return await session.list_tools()

    return asyncio.run(_run())


async def evaluate_single_task(
    qa_pair: dict[str, Any],
    args: argparse.Namespace,
    workdir: Path,
    task_index: int,
) -> dict[str, Any]:
    """Evaluate a single QA pair with the MCP server available to OpenCode."""
    print(f"Task {task_index + 1}: Running task with question: {qa_pair['question']}")

    run = run_question(qa_pair["question"], args, workdir)
    response_text = run["text"]
    response_value = extract_xml_content(response_text, "response")
    summary = extract_xml_content(response_text, "summary")
    feedback = extract_xml_content(response_text, "feedback")

    tool_metrics = run["tool_metrics"]

    return {
        "question": qa_pair["question"],
        "expected": qa_pair["answer"],
        "actual": response_value,
        "score": int(response_value == qa_pair["answer"]) if response_value else 0,
        "total_duration": run.get("duration", 0.0),
        "tool_calls": tool_metrics,
        "num_tool_calls": sum(len(m["durations"]) for m in tool_metrics.values()),
        "summary": summary,
        "feedback": feedback,
        "error": run["error"],
    }


REPORT_HEADER = """
# Evaluation Report

## Summary

- **Accuracy**: {correct}/{total} ({accuracy:.1f}%)
- **Model**: {model}
- **Average Task Duration**: {average_duration_s:.2f}s
- **Average Tool Calls per Task**: {average_tool_calls:.2f}
- **Total Tool Calls**: {total_tool_calls}

---
"""

TASK_TEMPLATE = """
### Task {task_num}

**Question**: {question}
**Ground Truth Answer**: `{expected_answer}`
**Actual Answer**: `{actual_answer}`
**Correct**: {correct_indicator}
**Duration**: {total_duration:.2f}s
**Tool Calls**: {tool_calls}
{error_line}
**Summary**
{summary}

**Feedback**
{feedback}

---
"""


async def run_evaluation(
    eval_path: Path,
    args: argparse.Namespace,
    workdir: Path,
) -> str:
    """Run evaluation with the MCP server available to OpenCode."""
    print("🚀 Starting Evaluation")
    print(f"🐘 Model: {args.model}")

    qa_pairs = parse_evaluation_file(eval_path)
    print(f"📋 Loaded {len(qa_pairs)} evaluation tasks")
    if not qa_pairs:
        raise SystemExit("Error: no qa_pair elements found in the evaluation file")

    results = []

    for i, qa_pair in enumerate(qa_pairs):
        print(f"Processing task {i + 1}/{len(qa_pairs)}")
        result = await evaluate_single_task(qa_pair, args, workdir, i)
        results.append(result)

    correct = sum(r["score"] for r in results)
    accuracy = (correct / len(results)) * 100 if results else 0
    average_duration_s = sum(r["total_duration"] for r in results) / len(results) if results else 0
    average_tool_calls = sum(r["num_tool_calls"] for r in results) / len(results) if results else 0
    total_tool_calls = sum(r["num_tool_calls"] for r in results)

    report = REPORT_HEADER.format(
        correct=correct,
        total=len(results),
        accuracy=accuracy,
        model=args.model,
        average_duration_s=average_duration_s,
        average_tool_calls=average_tool_calls,
        total_tool_calls=total_tool_calls,
    )

    report += "".join([
        TASK_TEMPLATE.format(
            task_num=i + 1,
            question=qa_pair["question"],
            expected_answer=qa_pair["answer"],
            actual_answer=result["actual"] or "N/A",
            correct_indicator="✅" if result["score"] else "❌",
            total_duration=result["total_duration"],
            tool_calls=json.dumps(result["tool_calls"], indent=2),
            error_line=(f"**Error**: {result['error']}\n" if result["error"] else ""),
            summary=result["summary"] or "N/A",
            feedback=result["feedback"] or "N/A",
        )
        for i, (qa_pair, result) in enumerate(zip(qa_pairs, results))
    ])

    return report


def parse_headers(header_list: list[str]) -> dict[str, str]:
    """Parse header strings in format 'Key: Value' into a dictionary."""
    headers = {}
    if not header_list:
        return headers

    for header in header_list:
        if ":" in header:
            key, value = header.split(":", 1)
            headers[key.strip()] = value.strip()
        else:
            print(f"Warning: Ignoring malformed header: {header}")
    return headers


def parse_env_vars(env_list: list[str]) -> dict[str, str]:
    """Parse environment variable strings in format 'KEY=VALUE' into a dictionary."""
    env = {}
    if not env_list:
        return env

    for env_var in env_list:
        if "=" in env_var:
            key, value = env_var.split("=", 1)
            env[key.strip()] = value.strip()
        else:
            print(f"Warning: Ignoring malformed environment variable: {env_var}")
    return env


async def main():
    parser = argparse.ArgumentParser(
        description="Evaluate MCP servers using test questions, driven by OpenCode",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Evaluate a local stdio MCP server
  python evaluation.py -t stdio -c python -a my_server.py eval.xml

  # Evaluate a remote (streamable HTTP) MCP server
  python evaluation.py -t http -u https://example.com/mcp -H "Authorization: Bearer token" eval.xml

  # Evaluate with a specific OpenCode model (provider/model form)
  python evaluation.py -t http -u https://example.com/mcp -m opencode-go/glm-5.3-flash eval.xml
        """,
    )

    parser.add_argument("eval_file", type=Path, help="Path to evaluation XML file")
    parser.add_argument("-t", "--transport", choices=["stdio", "http"], default="stdio",
                        help="Transport type: stdio (local command) or http (streamable HTTP URL). default: stdio")
    parser.add_argument("-m", "--model", default=DEFAULT_MODEL,
                        help=f"OpenCode model to use in provider/model form (default: {DEFAULT_MODEL})")
    parser.add_argument("--timeout", type=int, default=600,
                        help="Per-question timeout in seconds for `opencode run` (default: 600)")
    parser.add_argument("--keep-work", action="store_true",
                        help="Keep the temporary OpenCode project directory for debugging")

    stdio_group = parser.add_argument_group("stdio options")
    stdio_group.add_argument("-c", "--command", help="Command to run MCP server (stdio only)")
    stdio_group.add_argument("-a", "--args", nargs="+", help="Arguments for the command (stdio only)")
    stdio_group.add_argument("-e", "--env", nargs="+", help="Environment variables in KEY=VALUE format (stdio only)")

    remote_group = parser.add_argument_group("http options")
    remote_group.add_argument("-u", "--url", help="MCP server URL (http only)")
    remote_group.add_argument("-H", "--header", nargs="+", dest="headers", help="HTTP headers in 'Key: Value' format (http only)")

    parser.add_argument("-o", "--output", type=Path, help="Output file for evaluation report (default: stdout)")

    args = parser.parse_args()

    if not args.eval_file.exists():
        print(f"Error: Evaluation file not found: {args.eval_file}")
        sys.exit(1)

    args.headers = parse_headers(args.headers) if args.headers else None
    args.env = parse_env_vars(args.env) if args.env else None

    try:
        entry = build_mcp_entry(args)
    except SystemExit as e:
        print(e.code)
        sys.exit(1)

    print(f"🔗 MCP server: {args.transport} → {args.command or args.url}")

    tools = preflight_connection(args)
    if tools is not None:
        print(f"📋 Preflight: connected directly, {len(tools)} tools available")

    if shutil.which("opencode") is None:
        print("Error: `opencode` CLI not found on PATH.")
        sys.exit(1)

    workdir = Path(tempfile.mkdtemp(prefix="ua-mcp-eval-"))
    (workdir / "opencode.json").write_text(
        json.dumps({"$schema": CONFIG_SCHEMA, "mcp": {MCP_NAME: entry}}, indent=2)
    )
    print(f"📁 Sandbox project: {workdir} (project config merges with your global config)")

    try:
        report = await run_evaluation(args.eval_file, args, workdir)

        if args.output:
            args.output.write_text(report)
            print(f"\n✅ Report saved to {args.output}")
        else:
            print("\n" + report)
    except Exception:
        traceback.print_exc()
        sys.exit(1)
    finally:
        if args.keep_work:
            print(f"📁 Sandbox kept: {workdir}")
        else:
            shutil.rmtree(workdir, ignore_errors=True)


if __name__ == "__main__":
    asyncio.run(main())
