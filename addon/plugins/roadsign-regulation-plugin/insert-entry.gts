import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { RoadsignRegulationPluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/roadsign-regulation-plugin';

import RoadsignRegulationCard from '../../components/roadsign-regulation-plugin/roadsign-regulation-card';

export type RoadsignRegulationInsertEntryOptions = {
  options: RoadsignRegulationPluginOptions;
};

export const insertRoadsignRegulation = ({
  options,
}: RoadsignRegulationInsertEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: [
    'roadsign regulation',
    'traffic measure',
    'verkeersmaatregel',
    'regulation',
    'regelgeving',
  ],
  customComponent: <template>
    <RoadsignRegulationCard
      @controller={{@controller}}
      @options={{options}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
