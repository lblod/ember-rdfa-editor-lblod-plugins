import { action } from '@ember/object';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import { on } from '@ember/modifier';
import t from 'ember-intl/helpers/t';
import { InsertPaneButton } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';

import { SayController } from '@lblod/ember-rdfa-editor';
import { WorshipPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/worship-plugin';
import { WorshipService } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/worship-plugin/utils/fetchWorshipServices';
import { insertWorshipService } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/worship-plugin/utils/insertWorshipService';
import SearchModal from './search-modal';
import { UserGroupIcon } from '@lblod/ember-rdfa-editor-lblod-plugins/components/_private/appuniversum-icons';

interface Args {
  controller: SayController;
  config: WorshipPluginConfig;
  useInsertPaneButton?: boolean;
}

export default class WorshipPluginInsertComponent extends Component<Args> {
  @tracked showModal = false;

  get controller() {
    return this.args.controller;
  }

  @action
  openModal() {
    this.controller.focus();
    this.showModal = true;
  }

  @action
  closeModal() {
    this.showModal = false;
  }

  @action
  onInsert(service: WorshipService) {
    insertWorshipService(this.controller, service);
    this.closeModal();
  }

  <template>
    {{#if @useInsertPaneButton}}
      <InsertPaneButton @icon={{UserGroupIcon}} {{on 'click' this.openModal}}>
        {{t 'worship-plugin.insert.title'}}
      </InsertPaneButton>
    {{else}}
      <li class='au-c-list__item'>
        <AuButton
          @icon={{AddIcon}}
          @iconAlignment='left'
          @skin='link'
          {{on 'click' this.openModal}}
        >
          {{t 'worship-plugin.insert.title'}}
        </AuButton>
      </li>
    {{/if}}

    <SearchModal
      @open={{this.showModal}}
      @closeModal={{this.closeModal}}
      @config={{@config}}
      @onInsert={{this.onInsert}}
    />
  </template>
}
