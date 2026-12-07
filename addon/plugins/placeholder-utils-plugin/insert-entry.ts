import IntlService from 'ember-intl/services/intl';
import { NodeSelection } from '@lblod/ember-rdfa-editor';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';

export type InsertPlaceholderEntryOptions = {
  intl: IntlService;
};

export const insertPlaceholder = ({
  intl,
}: InsertPlaceholderEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('placeholder-utils-plugin.button-title'),
  icon: AddIcon,
  keywords: ['placeholder', 'plaatshouder'],
  onClick: (controller) => {
    controller.withTransaction((tr) => {
      tr.replaceSelectionWith(
        controller.schema.node('placeholder', {
          placeholderText: 'placeholder',
        }),
      );
      if (tr.selection.$anchor.nodeBefore) {
        const resolvedPos = tr.doc.resolve(
          tr.selection.anchor - tr.selection.$anchor.nodeBefore?.nodeSize,
        );
        tr.setSelection(new NodeSelection(resolvedPos));
      }
      return tr;
    });
  },
  disabled: (controller) => {
    const { selection, schema } = controller.activeEditorState;
    return (
      selection instanceof NodeSelection &&
      selection.node.type === schema.nodes.placeholder
    );
  },
});
