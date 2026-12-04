import IntlService from 'ember-intl/services/intl';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { insertMarcodeVariable } from '@lblod/ember-rdfa-editor-lblod-plugins/components/variable-plugin/marcode/insert';

export type InsertMarcodeEntryOptions = {
  intl: IntlService;
};

export const insertMarcode = ({
  intl,
}: InsertMarcodeEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('variable.marcode.insert'),
  icon: AddIcon,
  keywords: ['marcode'],
  onClick: (controller) => insertMarcodeVariable(controller, intl),
});
