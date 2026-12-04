import IntlService from 'ember-intl/services/intl';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { replaceSelectionWithAndSelectNode } from '@lblod/ember-rdfa-editor-lblod-plugins/commands';
import { createDateVariable } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/actions/create-date-variable';
import { CalendarNewIcon } from '@appuniversum/ember-appuniversum/components/icons/calendar-new';
export type InsertDateEntryOptions = {
  intl: IntlService;
};

export const insertDate = ({
  intl,
}: InsertDateEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('date-plugin.insert.date'),
  icon: CalendarNewIcon,
  keywords: ['date', 'datum'],
  onClick: (controller) => {
    const label = intl.t('variable.date.label', {
      locale: controller.documentLanguage,
    });
    const node = createDateVariable({
      schema: controller.schema,
      label,
    });
    controller.doCommand(replaceSelectionWithAndSelectNode(node), {
      view: controller.mainEditorView,
    });
  },
});
