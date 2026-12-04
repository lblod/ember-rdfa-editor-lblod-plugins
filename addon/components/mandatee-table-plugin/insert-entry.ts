import IntlService from 'ember-intl/services/intl';
import { TableInsertIcon } from '@appuniversum/ember-appuniversum/components/icons/table-insert';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { unwrap } from '@lblod/ember-rdfa-editor/utils/_private/option';

export type InsertMandateeTableEntryOptions = {
  intl: IntlService;
  defaultTag: string;
};

export const insertMandateeTable = ({
  intl,
  defaultTag,
}: InsertMandateeTableEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('mandatee-table-plugin.insert.title'),
  icon: TableInsertIcon,
  keywords: ['mandatee', 'mandataris', 'table', 'tabel'],
  onClick: (controller) => {
    const mandateeTable = unwrap(
      controller.schema.nodes.mandatee_table.createAndFill({
        tag: defaultTag,
      }),
    );
    controller.withTransaction((tr) => {
      return tr.replaceSelectionWith(mandateeTable);
    });
  },
});
