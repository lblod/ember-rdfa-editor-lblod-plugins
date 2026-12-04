import IntlService from 'ember-intl/services/intl';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import {
  canInsertArticle,
  insertArticleAtSelection,
  type InsertArticleOptions,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/decision-plugin/utils/insert-article';

export type InsertArticleEntryOptions = {
  intl: IntlService;
  label?: string;
  options?: InsertArticleOptions;
};

export const insertArticle = ({
  intl,
  label,
  options,
}: InsertArticleEntryOptions): InsertPaneAction => {
  const actionLabel = label ?? intl.t('besluit-plugin.insert.article');
  return {
    type: 'action',
    label: actionLabel,
    icon: AddIcon,
    keywords: ['article', 'artikel'],
    onClick: (controller) => insertArticleAtSelection(controller, options),
    disabled: (controller) => !canInsertArticle(controller, options),
  };
};
