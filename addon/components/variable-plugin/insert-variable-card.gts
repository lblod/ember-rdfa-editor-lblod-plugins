import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { type ComponentLike } from '@glint/template';
import { NodeSelection, SayController } from '@lblod/ember-rdfa-editor';
import { hasGroups } from '@lblod/ember-rdfa-editor/utils/node-utils';
import { service } from '@ember/service';
import IntlService from 'ember-intl/services/intl';
import t from 'ember-intl/helpers/t';
import AuCard from '@appuniversum/ember-appuniversum/components/au-card';
import AuContent from '@appuniversum/ember-appuniversum/components/au-content';
import AuHeading from '@appuniversum/ember-appuniversum/components/au-heading';
import PowerSelect from 'ember-power-select/components/power-select';

type VariableComponentArgs = {
  Args: {
    controller: SayController;
    options?: unknown;
    templateMode?: boolean;
  };
};
export type VariableConfig = {
  label: string;
  component: ComponentLike<VariableComponentArgs>;
  options?: unknown;
};

type Args = {
  controller: SayController;
  variableTypes: VariableConfig[];
  templateMode?: boolean;
};

export default class EditorPluginsInsertCodelistCardComponent extends Component<Args> {
  @tracked selectedVariable?: VariableConfig;

  @service declare intl: IntlService;

  get controller() {
    return this.args.controller;
  }

  @action
  updateSelectedVariable(variable: VariableConfig) {
    this.selectedVariable = variable;
  }

  get showCard() {
    // Do not show the card if a variable is selected.
    const { selection } = this.controller.mainEditorState;
    if (selection instanceof NodeSelection) {
      return !hasGroups(selection.node, 'variable');
    } else {
      return true;
    }
  }

  <template>
    {{#if this.showCard}}
      <AuCard
        @flex={{true}}
        @divided={{true}}
        @isOpenInitially={{true}}
        @expandable={{true}}
        @shadow={{true}}
        @size='small'
        {{! @glint-ignore: backwards compat with AU v3, remove if not supported anymore}}
        @disableAuContent={{true}}
        as |c|
      >
        <c.header>
          <AuHeading @level='3' @skin='6'>
            {{t 'variable-plugin.insert-variable'}}
          </AuHeading>
        </c.header>
        <c.content>
          <AuContent>
            <PowerSelect
              @allowClear={{false}}
              @searchEnabled={{false}}
              @options={{@variableTypes}}
              @selected={{this.selectedVariable}}
              @onChange={{this.updateSelectedVariable}}
              as |variable|
            >
              {{variable.label}}
            </PowerSelect>
            {{#if this.selectedVariable}}
              {{#let this.selectedVariable.component as |VariableComponent|}}
                <VariableComponent
                  @controller={{this.controller}}
                  @options={{this.selectedVariable.options}}
                  @templateMode={{@templateMode}}
                />
              {{/let}}
            {{/if}}
          </AuContent>
        </c.content>
      </AuCard>
    {{/if}}
  </template>
}
