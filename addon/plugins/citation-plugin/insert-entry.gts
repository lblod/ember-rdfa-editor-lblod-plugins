import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { CitationPluginEmberComponentConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/citation-plugin';

import CitationInsert from '../../components/citation-plugin/citation-insert';

export type CitationInsertOptions = {
  config: CitationPluginEmberComponentConfig;
};

export const insertCitation = ({
  config,
}: CitationInsertOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['citation', 'cite', 'citatie', 'citeren', 'decreet'],
  customComponent: <template>
    <CitationInsert
      @controller={{@controller}}
      @config={{config}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
