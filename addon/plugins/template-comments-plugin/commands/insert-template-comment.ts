import { findParentNode } from '@curvenote/prosemirror-utils';
import { Command, SayController } from '@lblod/ember-rdfa-editor';

/* insert before the first node in the selection
 * This avoids splitting up existing nodes and follows the logic
 * that a comment is desired before the place of the cursor
 */
export function insertTemplateComment(controller: SayController): Command {
  return (state, dispatch) => {
    if (!controller || controller.inEmbeddedView) return false;
    if (controller.mainEditorState.doc !== state.doc) {
      // TODO this shouldn't happen. Maybe we need to include this check in `inEmbeddedView`?
      console.warn(
        'Controller thinks we are not in an embedded view, but command was called with a state with a doc that is not the main one',
      );
      return false;
    }

    const selection = controller.mainEditorState.selection;
    const parent = findParentNode((node) => {
      return (
        node.type !== controller.schema.nodes.text &&
        node.type !== controller.schema.nodes.placeholder
      );
    })(selection);
    const newTemplateNode =
      controller.schema.nodes.templateComment.createAndFill();
    if (!newTemplateNode) return false;

    if (!parent) {
      // if no parent, selection is somewhere at the top of doc, so insert at start of doc
      if (dispatch) {
        const transaction = state.tr
          .insert(0, newTemplateNode)
          .scrollIntoView();

        dispatch(transaction);
        controller.focus();
      }
      return true;
    }

    // get the parent of parent
    // check what content is allowed (contentMatchAt) by using the "index"
    // check if template comment is allowed as comment.
    // In principle this should be the same as `CanAppend`, but this seems to work better.
    const insertPos = parent.pos;
    const resolvedPos = state.doc.resolve(insertPos);
    const parentAboveInsertion = resolvedPos.parent;
    const indexInParent = resolvedPos.index();
    const allowedContent = parentAboveInsertion.contentMatchAt(indexInParent);
    const allowed = allowedContent.matchType(newTemplateNode.type);
    if (!allowed) return false;
    if (dispatch) {
      const transaction = state.tr
        .insert(insertPos, newTemplateNode)
        .scrollIntoView();

      dispatch(transaction);
      controller.focus();
    }
    return true;
  };
}
