import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { WorshipPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/worship-plugin';

import WorshipInsert from '../../components/worship-plugin/insert';

export type WorshipInsertEntryOptions = {
  config: WorshipPluginConfig;
};

export const insertWorship = ({
  config,
}: WorshipInsertEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['worship', 'eredienst'],
  customComponent: <template>
    <WorshipInsert
      @controller={{@controller}}
      @config={{config}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
