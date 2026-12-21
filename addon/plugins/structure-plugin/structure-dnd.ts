import {
  dropPoint,
  EditorView,
  Fragment,
  NodeSelection,
  PNode,
  ProsePlugin,
  ResolvedPos,
  Slice,
} from '@lblod/ember-rdfa-editor';
import { RDF } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/constants';
import { getOutgoingTriple } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/namespace';
import { findRankInHierarchy } from './structure-types';

//Record the info of the dragged objects
type DraggedInfo = { node: PNode; pos: number; slice: Slice };
const draggedInfos = new WeakMap<EditorView, DraggedInfo>();

type ViewDragState = {
  input?: { mouseDown?: { done?: () => void } };
  dragging: { slice: Slice; node?: NodeSelection } | null;
};

type StructureAncestor = { node: PNode; rank: number | null };

type DropTarget = {
  parent: PNode;
  structureAncestor: StructureAncestor | null;
};

// Hijack PM native drag and drop to modify to our structure needs
export function structureDndPlugin(): ProsePlugin {
  return new ProsePlugin({
    props: {
      handleDOMEvents: {
        dragstart(view, event) {
          const info = dragstartStructure(view, event);
          if (!info) {
            draggedInfos.delete(view);
            return false;
          }
          const dragSlice = setStructureDragging(view, event, info);
          draggedInfos.set(view, { ...info, slice: dragSlice });
          return true;
        },
        dragend(view) {
          clearDragGhost();
          draggedInfos.delete(view);
          return false;
        },
        dragover(view, event) {
          return structureDrop(view, event, false);
        },
        drop(view, event) {
          const handled = structureDrop(view, event, true);
          draggedInfos.delete(view);
          clearDragGhost();
          return handled;
        },
      },
    },
  });
}

// Save the content for cross-editor/cross-window drop and mark the node as being dragged like PM does
function setStructureDragging(
  view: EditorView,
  event: DragEvent,
  info: { node: PNode; pos: number },
): Slice {
  const state = view as unknown as ViewDragState;
  const mouseDown = state.input?.mouseDown;

  // As we are hijacking the event we should call the mouseDown.done or else it will never be called
  if (mouseDown?.done) {
    mouseDown.done();
  }

  // A payload is still required for the browser to start the gesture at all;
  // plain text is enough, since cross-window structure drops are unsupported
  // and the actual move is performed from the tracked drag state, not the
  // clipboard.
  const dataTransfer = event.dataTransfer;
  if (dataTransfer) {
    dataTransfer.clearData();
    dataTransfer.setData('text/plain', info.node.textContent || '');
    dataTransfer.effectAllowed = 'move';
  }
  const dragSlice = new Slice(Fragment.from(info.node), 0, 0);
  state.dragging = {
    slice: dragSlice,
    node: NodeSelection.create(view.state.doc, info.pos),
  };
  setStructureDragGhost(view, event, info);
  return dragSlice;
}

const GHOST_OFFSET_X = 12;
const GHOST_OFFSET_Y = 16;
const GHOST_CLASS = 'say-structure-drag-ghost';
const GHOST_INVALID_CLASS = 'say-structure-drag-ghost--invalid';
let dragGhost: { overlay: HTMLElement } | null = null;

// 1x1 transparent canvas used to suppress the native drag ghost; I was seeing a race condition where the browser didn't
// decode the 1x1 image before the first drag started and then the native image was shown so I changed to a canvas where
// that shouldn't happen
let emptyImage: HTMLCanvasElement | undefined;
function getEmptyImage(): HTMLCanvasElement {
  if (!emptyImage) {
    emptyImage = document.createElement('canvas');
    emptyImage.width = 1;
    emptyImage.height = 1;
  }
  return emptyImage;
}

function setStructureDragGhost(
  view: EditorView,
  event: DragEvent,
  info: { node: PNode; pos: number },
): void {
  const dataTransfer = event.dataTransfer;
  const source = view.nodeDOM(info.pos) as Element;
  if (!dataTransfer || !(source instanceof HTMLElement)) {
    return;
  }
  clearDragGhost();
  dataTransfer.setDragImage(getEmptyImage(), 0, 0);
  const overlay = document.createElement('div');
  overlay.className = GHOST_CLASS;
  overlay.style.cssText = `position: fixed; top: 0; left: 0; width: ${source.offsetWidth}px;`;
  const clone = source.cloneNode(true) as HTMLElement;
  clone.style.margin = '0';
  overlay.appendChild(clone);
  document.body.appendChild(overlay);
  updateDragGhost(event, true);
  dragGhost = { overlay };
}

function updateDragGhost(event: DragEvent, allowed: boolean): void {
  if (!dragGhost) {
    return;
  }
  dragGhost.overlay.style.left = `${event.clientX + GHOST_OFFSET_X}px`;
  dragGhost.overlay.style.top = `${event.clientY - GHOST_OFFSET_Y}px`;
  dragGhost.overlay.classList.toggle(GHOST_INVALID_CLASS, !allowed);
}

function clearDragGhost(): void {
  if (!dragGhost) {
    return;
  }
  dragGhost.overlay.remove();
  dragGhost = null;
}

function dragstartStructure(
  view: EditorView,
  event: DragEvent,
): { node: PNode; pos: number } | null {
  const rawTarget = event.target;
  if (!(rawTarget instanceof Node)) {
    return null;
  }
  // This fires when the selection is the text node of the title of a structure, and we want
  // to get its parent
  const target =
    rawTarget instanceof HTMLElement ? rawTarget : rawTarget.parentElement;
  if (!target) {
    return null;
  }
  // Avoid dragging by the content, as this would disable text selections inside of it
  if (target.closest('.say-structure__content')) {
    return null;
  }
  const info = structureAtDomPosition(view, target);
  return info;
}

// Tries to find the structure at the dom position of the drag, either directly as the node selection or the container of it
function structureAtDomPosition(
  view: EditorView,
  target: Element,
): { node: PNode; pos: number } | null {
  let pos: number;
  try {
    pos = view.posAtDOM(target, 0);
  } catch {
    return null;
  }
  const doc = view.state.doc;
  if (typeof pos !== 'number' || pos > doc.content.size) {
    return null;
  }
  const nodeAfter = doc.nodeAt(pos);
  if (nodeAfter?.type.name === 'structure') {
    return { node: nodeAfter, pos };
  }
  const $pos = doc.resolve(pos);
  for (let depth = $pos.depth; depth > 0; depth--) {
    const node = $pos.node(depth);
    if (node.type.name === 'structure') {
      return { node, pos: $pos.before(depth) };
    }
  }
  return null;
}

function structureDrop(
  view: EditorView,
  event: DragEvent,
  isDropEvent: boolean,
): boolean {
  const info = draggedInfos.get(view);
  if (!info) {
    return false;
  }
  const pos = dropPosition(view, event);
  if (pos === null) {
    updateDragGhost(event, false);
    setDropEffect(event, false);
    return true;
  }
  const parent = view.state.doc.resolve(info.pos).parent;
  const { slice: dragSlice } = info;
  const positionOutOfSameStructureType = movePositionOutOfSameStructureType(
    view,
    resolveDropPos(view, pos, dragSlice),
    info.node,
  );

  const resolvedPos = parent
    ? movePositionIntoContainer(
        view,
        positionOutOfSameStructureType,
        dragSlice,
        parent,
      )
    : positionOutOfSameStructureType;
  const allowed = dropIsAllowed(info.node, parent, analyzeTarget(resolvedPos));
  updateDragGhost(event, allowed);
  setDropEffect(event, allowed);
  if (!allowed) {
    return true;
  }
  if (isDropEvent) {
    performStructureDrop(view, info, resolvedPos.pos);
  }
  event.preventDefault();
  return true;
}

function setDropEffect(event: DragEvent, allowed: boolean): void {
  const dataTransfer = event.dataTransfer;
  if (dataTransfer) {
    dataTransfer.dropEffect = allowed ? 'move' : 'none';
  }
}

function dropPosition(view: EditorView, event: Event): number | null {
  const coords = {
    left: (event as DragEvent).clientX,
    top: (event as DragEvent).clientY,
  };
  return view.posAtCoords(coords)?.pos ?? null;
}

function resolveDropPos(
  view: EditorView,
  pos: number,
  slice: Slice,
): ResolvedPos {
  const dropPos = dropPoint(view.state.doc, pos, slice) ?? pos;
  return view.state.doc.resolve(dropPos);
}

// This is needed because sometimes the position drops into the first or last position of the same kind of structure
// even if you want to move it directly above or below, so this feels like the plugin randomly doesn't work
function movePositionOutOfSameStructureType(
  view: EditorView,
  position: ResolvedPos,
  dragged: PNode,
): ResolvedPos {
  if (position.parent.type.name !== 'structure') {
    return position;
  }
  const structure = position.parent;
  const draggedType = structureTypes(dragged);
  if (!draggedType || structureTypes(structure) !== draggedType) {
    return position;
  }

  const atContentEnd = position.nodeAfter === null;
  const atContentStart = position.nodeBefore === null;
  if (!atContentEnd && !atContentStart) {
    return position;
  }
  const projected = atContentEnd
    ? position.after(position.depth)
    : position.before(position.depth);
  return view.state.doc.resolve(projected);
}

// This is needed because sometimes when you try to drag the structure to the first or last position of the container it sometimes goes one
// level up and then it feels like it randomly doesn't work
function movePositionIntoContainer(
  view: EditorView,
  position: ResolvedPos,
  slice: Slice,
  ownContainer: PNode,
): ResolvedPos {
  if (
    ownContainer.type.name === 'structure' ||
    position.parent === ownContainer
  ) {
    return position;
  }
  let target: number | null = null;
  if (position.nodeAfter === ownContainer) {
    target = position.pos + 1;
  } else if (position.nodeBefore === ownContainer) {
    target = position.pos - 1;
  }
  if (target === null || target < 1 || target >= view.state.doc.content.size) {
    return position;
  }
  const projectedPos = dropPoint(view.state.doc, target, slice) ?? target;
  const projectedResolved = view.state.doc.resolve(projectedPos);
  if (projectedResolved.parent !== ownContainer) {
    return position;
  }
  return projectedResolved;
}

function analyzeTarget($pos: ResolvedPos): DropTarget {
  let structureAncestor: StructureAncestor | null = null;
  for (let depth = $pos.depth; depth > 0; depth--) {
    const node = $pos.node(depth);
    if (!structureAncestor && node.type.name === 'structure') {
      structureAncestor = { node, rank: hierarchyRank(node) };
    }
  }
  return { parent: $pos.parent, structureAncestor };
}

function dropIsAllowed(
  dragged: PNode,
  draggedParentNode: PNode | null,
  target: DropTarget,
): boolean {
  const draggedRank = hierarchyRank(dragged);
  const draggedType = structureTypes(dragged);

  // If the drop target is the same parent as the origin we allow
  if (draggedParentNode && target.parent === draggedParentNode) {
    return true;
  }

  // If it tries to drop into another structure of the same kind we don't allow
  if (
    target.structureAncestor &&
    draggedType &&
    structureTypes(target.structureAncestor.node) === draggedType
  ) {
    return false;
  }

  // For different kinds of structures check the rank
  if (target.structureAncestor) {
    const { rank } = target.structureAncestor;
    if (draggedRank === null) {
      return rank !== null;
    }
    return rank !== null && draggedRank > rank;
  }

  // Everything else not allowed
  return false;
}

function performStructureDrop(
  view: EditorView,
  info: { node: PNode; pos: number },
  pos: number,
): void {
  const from = info.pos;
  const to = from + info.node.nodeSize;
  // Dropping the node onto its own current range is a no-op.
  if (pos >= from && pos < to) {
    view.focus();
    return;
  }
  const tr = view.state.tr;
  tr.deleteRange(from, to);
  const insertPos = tr.mapping.map(pos);
  tr.replaceWith(insertPos, insertPos, info.node);
  const insertPosResolved = tr.doc.resolve(insertPos);
  tr.setSelection(new NodeSelection(insertPosResolved));
  view.dispatch(tr);
  view.focus();
}

function hierarchyRank(node: PNode): number | null {
  const rdfType = getOutgoingTriple(node.attrs, RDF('type'))?.object.value;
  if (!rdfType) {
    return null;
  }
  const rank = findRankInHierarchy(rdfType);

  return rank != null && rank >= 0 ? rank : null;
}

const structureTypes = (node: PNode | null): string | undefined =>
  node?.attrs.structureType as string | undefined;
