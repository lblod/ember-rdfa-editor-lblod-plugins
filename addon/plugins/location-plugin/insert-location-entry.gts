import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';

import LocationInsert, {
  type Signature,
} from '../../components/location-plugin/insert';

export type LocationInsertEntryOptions = Omit<
  Signature['Args'],
  'controller' | 'useInsertPaneButton'
>;

export const insertLocation = ({
  config,
  defaultMunicipality,
  templateMode,
  locationTypes,
  insertPlaceholder,
}: LocationInsertEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['location', 'locatie', 'plaats', 'address', 'adres'],
  customComponent: <template>
    <LocationInsert
      @controller={{@controller}}
      @config={{config}}
      @defaultMunicipality={{defaultMunicipality}}
      @templateMode={{templateMode}}
      @locationTypes={{locationTypes}}
      @insertPlaceholder={{insertPlaceholder}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
