import type { SayController } from '@lblod/ember-rdfa-editor';
import { getCurrentBesluitRange } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/decision-utils';
import type { StructurePluginOptions } from '../../structure-plugin/structure-types';
import { insertArticle } from '../actions/insert-article';
import { buildArticleStructure } from './build-article-structure';

export type InsertArticleOptions = StructurePluginOptions & {
  insertFreely?: boolean;
  /** Pass a decision URI instead of finding one in the document. Implies `insertFreely`. */
  decisionUri?: string;
};

function canInsertFreely(options?: InsertArticleOptions) {
  return Boolean(options?.insertFreely || options?.decisionUri);
}

function getDecisionUri(controller: SayController): string | undefined {
  return getCurrentBesluitRange(controller)?.node.attrs.subject;
}

export function canInsertArticle(
  controller: SayController,
  options?: InsertArticleOptions,
): boolean {
  if (canInsertFreely(options)) {
    return true;
  }
  const decisionUri = getDecisionUri(controller);
  if (!decisionUri) {
    return false;
  }
  const article = buildArticleStructure(
    controller.schema,
    options?.uriGenerator,
  );
  return insertArticle({ node: article, decisionUri })(
    controller.mainEditorState,
  ).result;
}

export function insertArticleAtSelection(
  controller: SayController,
  options?: InsertArticleOptions,
) {
  const node = buildArticleStructure(
    controller.schema,
    options?.uriGenerator,
    options?.decisionUri,
  );

  if (canInsertFreely(options)) {
    controller.withTransaction(
      () =>
        insertArticle({ node, insertFreely: true })(controller.mainEditorState)
          .transaction,
      { view: controller.mainEditorView },
    );
    controller.focus();
    return;
  }

  const decisionUri = getDecisionUri(controller);
  if (!decisionUri) {
    return;
  }
  controller.withTransaction(
    () =>
      insertArticle({ node, decisionUri })(controller.mainEditorState)
        .transaction,
    { view: controller.mainEditorView },
  );
  controller.focus();
}
