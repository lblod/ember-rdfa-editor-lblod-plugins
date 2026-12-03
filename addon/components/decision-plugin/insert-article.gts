import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import { on } from '@ember/modifier';
import { action } from '@ember/object';
import Component from '@glimmer/component';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import { SayController } from '@lblod/ember-rdfa-editor';
import { not } from 'ember-truth-helpers';
import { service } from '@ember/service';
import IntlService from 'ember-intl/services/intl';
import {
  canInsertArticle,
  insertArticleAtSelection,
  type InsertArticleOptions,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/decision-plugin/utils/insert-article';

export type { InsertArticleOptions };

interface Sig {
  Args: {
    controller: SayController;
    label?: string;
    options?: InsertArticleOptions;
  };
}

export default class InsertArticleComponent extends Component<Sig> {
  @service declare intl: IntlService;

  get controller() {
    return this.args.controller;
  }

  get options() {
    return this.args.options;
  }

  get label() {
    return this.args.label ?? this.intl.t('besluit-plugin.insert.article');
  }

  get canInsert() {
    return canInsertArticle(this.controller, this.options);
  }

  @action
  doInsert() {
    insertArticleAtSelection(this.controller, this.options);
  }

  <template>
    <li class='au-csidebar-list__item'>
      <AuButton
        @icon={{AddIcon}}
        @iconAlignment='left'
        @skin='link'
        @disabled={{not this.canInsert}}
        {{on 'click' this.doInsert}}
      >
        {{this.label}}
      </AuButton>
    </li>
  </template>
}
