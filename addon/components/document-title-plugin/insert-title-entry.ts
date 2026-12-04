import IntlService from 'ember-intl/services/intl';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import insertDocumentTitleCommand from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-title-plugin/commands/insert-document-title';

export type InsertDocumentTitleEntryOptions = {
  intl: IntlService;
};

export const insertDocumentTitle = ({
  intl,
}: InsertDocumentTitleEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('document-title-plugin.insert-title'),
  icon: AddIcon,
  keywords: ['document title', 'title', 'documenttitel', 'titel'],
  onClick: (controller) => {
    controller.doCommand(
      insertDocumentTitleCommand({
        placeholder: intl.t(
          'document-title-plugin.document-title-placeholder',
          { locale: controller.documentLanguage },
        ),
      }),
      { view: controller.mainEditorView },
    );
    controller.focus();
  },
  disabled: (controller) =>
    !controller.checkCommand(
      insertDocumentTitleCommand({
        placeholder: intl.t(
          'document-title-plugin.document-title-placeholder',
          { locale: controller.documentLanguage },
        ),
      }),
      { view: controller.mainEditorView },
    ),
});
