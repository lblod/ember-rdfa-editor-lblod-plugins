import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { LpdcPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/lpdc-plugin';

import LpdcInsert from '../../components/lpdc-plugin/lpdc-insert';

export type LpdcInsertEntryOptions = {
  config: LpdcPluginConfig;
};

export const insertLpdc = ({
  config,
}: LpdcInsertEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['lpdc', 'product', 'dienst', 'service'],
  customComponent: <template>
    <LpdcInsert
      @controller={{@controller}}
      @config={{config}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
