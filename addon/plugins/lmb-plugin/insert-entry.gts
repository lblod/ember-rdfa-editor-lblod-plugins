import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { LmbPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/lmb-plugin';

import LmbInsert from '../../components/lmb-plugin/insert';

export type LmbInsertEntryOptions = {
  config: LmbPluginConfig;
};

export const insertLmb = ({
  config,
}: LmbInsertEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['electee', 'verkozene', 'person', 'persoon', 'lmb'],
  customComponent: <template>
    <LmbInsert
      @controller={{@controller}}
      @config={{config}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
