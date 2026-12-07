import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { ResolvedPNode } from '@lblod/ember-rdfa-editor/utils/_private/types';
import type { SnippetPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin';

import SnippetInsertRdfa from '../../components/snippet-plugin/snippet-insert-rdfa';

export type SnippetInsertRdfaEntryOptions = {
  config: SnippetPluginConfig;
  /**
   * Optional node to insert the snippet into.
   * Defaults to the active editable node.
   */
  node?: ResolvedPNode;
};

export const insertSnippetRdfa = ({
  config,
  node,
}: SnippetInsertRdfaEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['snippet', 'fragment'],
  customComponent: <template>
    <SnippetInsertRdfa
      @controller={{@controller}}
      @config={{config}}
      @node={{node}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
