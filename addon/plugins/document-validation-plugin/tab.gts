import { AlertTriangleIcon } from '@appuniversum/ember-appuniversum/components/icons/alert-triangle';
import { RenewIcon } from '@appuniversum/ember-appuniversum/components/icons/renew';
import type { TOC } from '@ember/component/template-only';
import { action } from '@ember/object';
import Component from '@glimmer/component';
import { SayController } from '@lblod/ember-rdfa-editor';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs.gts';
import DocumentValidationPaneUICard from '@lblod/ember-rdfa-editor-lblod-plugins/components/document-validation-plugin/pane-ui';
import {
  documentValidationPluginKey,
  DocumentValidationPluginArgs,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-validation-plugin';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import { on } from '@ember/modifier';

type DocumentValidationPaneSignature = {
  Args: {
    controller: SayController;
    config: DocumentValidationPluginArgs;
  };
};
class DocumentValidationPane extends Component<DocumentValidationPaneSignature> {
  @action
  async validateDocument() {
    const controller = this.args.controller;
    if (!controller) return;
    const pluginState = documentValidationPluginKey.getState(
      controller.mainEditorView.state,
    );
    if (!pluginState) return;
    const { validationCallback } = pluginState;
    await validationCallback(controller.mainEditorView, controller.htmlContent);
  }
  <template>
    <div
      class='au-u-flex au-u-flex--column au-u-flex--spaced-tiny au-u-flex--vertical-end'
    >
      <AuButton
        @skin='link'
        @icon={{RenewIcon}}
        {{on 'click' this.validateDocument}}
      >
        Validate Document
      </AuButton>
      <DocumentValidationPaneUICard
        @controller={{@controller}}
        @enableDeveloperInfo={{@config.enableDeveloperInfo}}
      />
    </div>
  </template>
}

export const documentValidationTab = ({
  id,
  config,
}: {
  id?: string;
  config: DocumentValidationPluginArgs;
}): EditorTab => ({
  id,
  title: 'Document Validation',
  icon: AlertTriangleIcon,
  panelContent: <template>
    <DocumentValidationPane @controller={{@controller}} @config={{config}} />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
