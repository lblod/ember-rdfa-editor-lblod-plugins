import Component from '@glimmer/component';
import { type BesluitType } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/fetchBesluitTypes';
import BesluitTypeSelect from '@lblod/ember-rdfa-editor-lblod-plugins/components/besluit-type-plugin/besluit-type-select';
import { type BesluitTypeInstance } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/besluit-type-instances';

interface Sig {
  Args: {
    types: BesluitType[];
    selectedType?: BesluitTypeInstance;
    setType: (selected: BesluitTypeInstance) => void;
    required?: boolean;
    renderInPlace?: boolean;
    disabled?: boolean;
    incompleteTypeWarningSkin?: 'warning' | 'error' | 'info' | 'success';
  };
  Element: HTMLDivElement;
}

export default class BesluitTypePluginBesluitTypeSelectComponent extends Component<Sig> {
  updateParentType = (selected: BesluitType) => {
    this.args.setType({ parent: selected });
  };

  updateSubType = (selected: BesluitType) => {
    if (this.args.selectedType) {
      this.args.setType({
        parent: this.args.selectedType.parent,
        subType: selected,
      });
    }
  };

  updateSubSubType = (selected: BesluitType) => {
    if (this.args.selectedType) {
      this.args.setType({
        parent: this.args.selectedType.parent,
        subType: this.args.selectedType.subType,
        subSubType: selected,
      });
    }
  };
  get renderInPlace() {
    if (this.args.renderInPlace === false) return false;
    return true;
  }

  <template>
    <div ...attributes>
      <BesluitTypeSelect
        @fieldNameTranslation='besluit-type-plugin.dt'
        @besluitTypes={{@types}}
        @onchange={{this.updateParentType}}
        @selected={{@selectedType.parent}}
        @showWarningWhenEmpty={{false}}
        @required={{@required}}
        @renderInPlace={{this.renderInPlace}}
        @disabled={{@disabled}}
        @incompleteTypeWarningSkin={{@incompleteTypeWarningSkin}}
      />
      {{#if @selectedType.parent.subTypes.length}}
        <BesluitTypeSelect
          @fieldNameTranslation='besluit-type-plugin.sub-type'
          @besluitTypes={{@selectedType.parent.subTypes}}
          @onchange={{this.updateSubType}}
          @selected={{@selectedType.subType}}
          @showWarningWhenEmpty={{true}}
          @required={{@required}}
          @renderInPlace={{this.renderInPlace}}
          @disabled={{@disabled}}
          @incompleteTypeWarningSkin={{@incompleteTypeWarningSkin}}
        />
      {{/if}}
      {{#if @selectedType.subType.subTypes.length}}
        <BesluitTypeSelect
          @fieldNameTranslation='besluit-type-plugin.sub-type'
          @besluitTypes={{@selectedType.subType.subTypes}}
          @onchange={{this.updateSubSubType}}
          @selected={{@selectedType.subSubType}}
          @showWarningWhenEmpty={{true}}
          @required={{@required}}
          @renderInPlace={{this.renderInPlace}}
          @disabled={{@disabled}}
          @incompleteTypeWarningSkin={{@incompleteTypeWarningSkin}}
        />
      {{/if}}
    </div>
  </template>
}
