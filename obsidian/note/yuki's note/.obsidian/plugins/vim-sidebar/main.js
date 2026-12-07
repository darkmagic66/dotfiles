const { Plugin } = require("obsidian");

const METHODS = {
  j: "onKeyArrowDown",
  k: "onKeyArrowUp",
  h: "onKeyArrowLeft",
  l: "onKeyArrowRight",
  o: "onKeyOpen",
};

module.exports = class VimSidebarPlugin extends Plugin {
  onload() {
    this.addCommand({
      id: "focus-left",
      name: "Focus left sidebar",
      callback: () => this.focusSidebar("left"),
    });
    this.addCommand({
      id: "focus-right",
      name: "Focus right sidebar",
      callback: () => this.focusSidebar("right"),
    });
    this.addCommand({
      id: "focus-explorer",
      name: "Focus file explorer",
      callback: () => this.focusExplorer(),
    });
    this.addCommand({
      id: "focus-editor",
      name: "Focus editor",
      callback: () => this.focusEditor(),
    });
    this.registerDomEvent(document, "keydown", (e) => this.handleKey(e), {
      capture: true,
    });
  }

  splitFor(el) {
    const { leftSplit, rightSplit } = this.app.workspace;
    if (leftSplit?.containerEl?.contains(el)) return leftSplit;
    if (rightSplit?.containerEl?.contains(el)) return rightSplit;
    return null;
  }

  activeLeafIn(split) {
    let leaf = null;
    let best = -1;
    this.app.workspace.iterateAllLeaves((l) => {
      if (!split.containerEl.contains(l.containerEl)) return;
      const t = l.activeTime ?? 0;
      if (t > best) {
        best = t;
        leaf = l;
      }
    });
    return leaf;
  }

  isThaiInsertKey(e) {
    if (!e.key || !/[\u0E00-\u0E7F]/.test(e.key)) return false;
    const target = e.target;
    if (!(target instanceof HTMLElement) || !target.closest(".cm-editor")) return false;
    const vimrc = this.app.plugins.plugins["obsidian-vimrc-support"];
    if (vimrc?.isInsertMode) return true;
    const cm = this.app.workspace.activeEditor?.editor?.cm;
    return !!cm?.state?.vim?.insertMode;
  }

  handleKey(e) {
    if (e.defaultPrevented || e.isComposing) return;
    if (e.metaKey || e.ctrlKey || e.altKey) return;

    // CodeMirror names keys by physical keyCode, so Thai ่/า (the J/K keys)
    // arrive as j/k and fire insert-mode mappings. In insert mode, keep Thai
    // keydowns away from Vim; the browser still inserts the characters.
    if (this.isThaiInsertKey(e)) {
      e.stopPropagation();
      return;
    }

    const method = METHODS[e.key];
    if (!method) return;

    const target = e.target;
    if (!(target instanceof HTMLElement)) return;
    if (target.isContentEditable) return;
    if (/^(INPUT|TEXTAREA|SELECT)$/.test(target.tagName)) return;

    const split = this.splitFor(target);
    if (!split) return;
    const leaf = this.activeLeafIn(split);
    const tree = leaf?.view?.tree;
    if (!tree || typeof tree[method] !== "function") return;

    e.preventDefault();
    e.stopPropagation();
    if (!tree.focusedItem) tree.initializeKeyboardNav?.();
    tree[method](e);

    // Obsidian's tree hands focus back to <body> after a move; keep it in
    // the sidebar so the next j/k/h/l still reaches this handler. `o` opens
    // a file (and should move focus to the editor), so don't refocus then.
    if (e.key !== "o") {
      const el = tree.containerEl || leaf.view?.containerEl;
      if (el && document.activeElement !== el) {
        el.setAttribute("tabindex", "-1");
        el.focus();
      }
    }
  }

  focusSidebar(which) {
    const split =
      which === "left"
        ? this.app.workspace.leftSplit
        : this.app.workspace.rightSplit;
    if (!split) return;
    if (split.collapsed) split.expand();
    const leaf = this.activeLeafIn(split);
    if (leaf) this.focusLeaf(leaf);
  }

  focusExplorer() {
    this.app.commands.executeCommandById("file-explorer:open");
    const leaf = this.app.workspace.getLeavesOfType("file-explorer")[0];
    if (leaf) this.focusLeaf(leaf);
  }

  focusLeaf(leaf) {
    const view = leaf.view;
    const el = view?.tree?.containerEl || view?.containerEl;
    if (!el) return;
    el.setAttribute("tabindex", "-1");
    el.focus();
    view?.tree?.initializeKeyboardNav?.();
  }

  focusEditor() {
    // app.workspace.activeEditor is null while a sidebar has focus, so use
    // the most recently active Markdown leaf instead.
    let leaf = null;
    let best = -1;
    for (const l of this.app.workspace.getLeavesOfType("markdown")) {
      const t = l.activeTime ?? 0;
      if (t > best) {
        best = t;
        leaf = l;
      }
    }
    leaf?.view?.editor?.focus?.();
  }
};
