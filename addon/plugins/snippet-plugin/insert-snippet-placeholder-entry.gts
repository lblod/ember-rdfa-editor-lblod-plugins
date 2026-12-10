import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { SnippetPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin';

import SnippetInsertPlaceholder from '../../components/snippet-plugin/snippet-insert-placeholder';

export type SnippetInsertPlaceholderEntryOptions = {
  config: SnippetPluginConfig;
};

export const insertSnippetPlaceholder = ({
  config,
}: SnippetInsertPlaceholderEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['snippet', 'fragment', 'placeholder', 'plaatshouder'],
  customComponent: <template>
    <SnippetInsertPlaceholder
      @controller={{@controller}}
      @config={{config}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
