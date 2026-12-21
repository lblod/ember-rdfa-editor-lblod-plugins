import { AlertTriangleIcon } from '@appuniversum/ember-appuniversum/components/icons/alert-triangle';
import type { TOC } from '@ember/component/template-only';

import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import type { EditorTabBadge } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import DocumentValidationPaneUICard from '@lblod/ember-rdfa-editor-lblod-plugins/components/document-validation-plugin/pane-ui';
import {
  documentValidationPluginKey,
  type DocumentValidationPluginArgs,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-validation-plugin';
import IntlService from 'ember-intl/services/intl';

const documentValidationErrorsBadge = (controller: SayController) => {
  const state = documentValidationPluginKey.getState(
    controller.mainEditorState,
  );
  // Info-level properties are not counted as a problem on the tab badge
  const count = state?.propertiesWithErrors?.filter(
    (property) =>
      state.rules.find((rule) => rule.shaclRule === property.shape)?.level !==
      'info',
  ).length;
  if (!count) {
    return undefined;
  }
  const badge: EditorTabBadge = { number: count, skin: 'warning' };
  return badge;
};

export const documentValidationTab = ({
  id,
  config,
  intl,
}: {
  id?: string;
  config: DocumentValidationPluginArgs;
  intl: IntlService;
}): EditorTab => ({
  id,
  title: intl.t('document-validation-plugin.tab-title'),
  icon: AlertTriangleIcon,
  badge: documentValidationErrorsBadge,
  panelContent: <template>
    <div
      class='au-u-flex au-u-flex--column au-u-flex--spaced-tiny au-u-flex--vertical-end'
    >
      <DocumentValidationPaneUICard
        @controller={{@controller}}
        @enableDeveloperInfo={{config.enableDeveloperInfo}}
        @showRulesWithoutErrors={{config.showRulesWithoutErrors}}
      />
    </div>
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
