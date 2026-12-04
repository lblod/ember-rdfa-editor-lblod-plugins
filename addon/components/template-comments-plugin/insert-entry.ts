import IntlService from 'ember-intl/services/intl';
import { CommentIcon } from '@appuniversum/ember-appuniversum/components/icons/comment';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { insertTemplateComment as insertTemplateCommentCommand } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/template-comments-plugin/commands/insert-template-comment';

export type InsertTemplateCommentEntryOptions = {
  intl: IntlService;
};

export const insertTemplateComment = ({
  intl,
}: InsertTemplateCommentEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('template-comments-plugin.insert.title'),
  icon: CommentIcon,
  keywords: ['template comment', 'toelichting', 'comment'],
  onClick: (controller) =>
    controller.doCommand(insertTemplateCommentCommand(controller)),
  disabled: (controller) =>
    !controller.checkCommand(insertTemplateCommentCommand(controller)),
});
