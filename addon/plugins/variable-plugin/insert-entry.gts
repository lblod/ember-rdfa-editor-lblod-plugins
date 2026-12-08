import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';

import InsertVariableCard, {
  type VariableConfig,
} from '../../components/variable-plugin/insert-variable-card';

export type InsertVariableCardEntryOptions = {
  variableTypes: VariableConfig[];
  templateMode?: boolean;
};

export const insertVariableCard = ({
  variableTypes,
  templateMode,
}: InsertVariableCardEntryOptions): InsertPaneAction => ({
  type: 'action',
  keywords: ['variable', 'variabele'],
  customComponent: <template>
    <InsertVariableCard
      @controller={{@controller}}
      @variableTypes={{variableTypes}}
      @templateMode={{templateMode}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
