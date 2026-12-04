import { action } from '@ember/object';
import Component from '@glimmer/component';
import { SayController } from '@lblod/ember-rdfa-editor';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import { on } from '@ember/modifier';
import t from 'ember-intl/helpers/t';
import not from 'ember-truth-helpers/helpers/not';
import { insertTemplateComment } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/template-comments-plugin/commands/insert-template-comment';

type Args = {
  controller: SayController;
};

export default class TemplateCommentsPluginInsertCardComponent extends Component<Args> {
  AddIcon = AddIcon;

  get controller() {
    return this.args.controller;
  }

  get canInsert() {
    return this.controller.checkCommand(insertTemplateComment(this.controller));
  }

  @action
  doInsert() {
    this.controller.doCommand(insertTemplateComment(this.controller));
  }

  <template>
    <li class='au-c-list__item'>
      <AuButton
        @icon={{this.AddIcon}}
        @iconAlignment='left'
        @skin='link'
        @disabled={{not this.canInsert}}
        {{on 'click' this.doInsert}}
      >
        {{t 'template-comments-plugin.insert.title'}}
      </AuButton>
    </li>
  </template>
}
