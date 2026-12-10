import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { SayController } from '@lblod/ember-rdfa-editor';
import IntlService from 'ember-intl/services/intl';
import t from 'ember-intl/helpers/t';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import { replaceSelectionWithAndSelectNode } from '@lblod/ember-rdfa-editor-lblod-plugins/commands';
import { createCodelistVariable } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/actions/create-codelist-variable';
import { hardcodedMarcodeList } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables/marcode';

export function insertMarcodeVariable(
  controller: SayController,
  intl: IntlService,
) {
  const label = intl.t('variable.marcode.label', {
    locale: controller.documentLanguage,
  });

  const node = createCodelistVariable({
    schema: controller.schema,
    // It's not clear if this should always be single, or whether we need to add a way to set it
    selectionStyle: 'single',
    codelist: 'http://example.org/this/doesnt/exist/yet',
    source: 'https://data.lblod.info/sparql',
    // This list is huge, but this hack also seems to be temporary... Maybe we should keep the
    // list in code instead of in the doc?
    hardcodedOptionList: hardcodedMarcodeList,
    label,
    hasNonLiteralContents: true,
  });
  controller.doCommand(replaceSelectionWithAndSelectNode(node), {
    view: controller.mainEditorView,
  });
}

type Sig = {
  Args: {
    controller: SayController;
    templateMode?: boolean;
  };
};

export default class MarcodeInsertComponent extends Component<Sig> {
  @service declare intl: IntlService;

  get controller() {
    return this.args.controller;
  }

  @action
  insert() {
    insertMarcodeVariable(this.controller, this.intl);
  }

  <template>
    <li class='au-c-list__item'>
      <AuButton
        @icon={{AddIcon}}
        @iconAlignment='left'
        @skin='link'
        {{on 'click' this.insert}}
      >
        {{t 'variable.marcode.insert'}}
      </AuButton>
    </li>
  </template>
}
