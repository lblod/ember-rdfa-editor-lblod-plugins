import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type {
  SnippetListProperties,
  SnippetPluginConfig,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin';

import SnippetInsert from '../../components/snippet-plugin/snippet-insert';

export type SnippetInsertEntryOptions = {
  config: SnippetPluginConfig;
  listProperties?: SnippetListProperties;
  allowMultipleSnippets?: boolean;
};

export const insertSnippet = ({
  config,
  listProperties,
  allowMultipleSnippets,
}: SnippetInsertEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['snippet', 'fragment'],
  customComponent: <template>
    <SnippetInsert
      @controller={{@controller}}
      @config={{config}}
      @listProperties={{listProperties}}
      @allowMultipleSnippets={{allowMultipleSnippets}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
