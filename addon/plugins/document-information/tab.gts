import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import type { SayController } from '@lblod/ember-rdfa-editor';
import type { BesluitTypePluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin';
import type { BesluitTopicPluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-topic-plugin';
import fetchBesluitTypes from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/fetchBesluitTypes';
import {
  checkBesluitTypeInstance,
  isValidTypeChoice,
  type BesluitTypeInstance,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/besluit-type-instances';
import { setBesluitType } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/set-besluit-type';
import {
  fetchBesluitTopics,
  type BesluitTopic,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-topic-plugin/utils/fetchBesluitTopics';
import { updateBesluitTopicResource } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-topic-plugin/commands/update-besluit-topic-resource';
import { extractBesluitTopicUris } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-topic-plugin/utils/extract-besluit-topic-uris';
import {
  getCurrentBesluitRange,
  getCurrentBesluitURI,
} from '@lblod/ember-rdfa-editor-lblod-plugins/utils/decision-utils';
import BesluitTypeField from './_private/besluit-type-field';
import BesluitTopicField from './_private/besluit-topic-field';
import { WithBoundArgs } from '@glint/template';
import { not } from 'ember-truth-helpers';
import {
  BesluitTargetGroup,
  BesluitTargetGroupPluginOptions,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-target-group-plugin/types';
import { fetchBesluitTargetGroups } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-target-group-plugin/queries';
import { extractBesluitTargetGroupUris } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-target-group-plugin/extract-besluit-target-group-uris';
import { setBesluitTargetGroups } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-target-group-plugin/set-besluit-target-groups';
import { getPromiseState } from 'reactiveweb/get-promise-state';
import { toBool } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/_private/boolean';
import BesluitTargetGroupField from '@lblod/ember-rdfa-editor-lblod-plugins/components/besluit-target-group-plugin/besluit-target-group-field';
import { service } from '@ember/service';
import IntlService from 'ember-intl/services/intl';
import { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import { TagIcon } from '@appuniversum/ember-appuniversum/components/icons/tag';
import { TOC } from '@ember/component/template-only';

interface Sig {
  Args: {
    controller: SayController;
    besluitTypeOptions?: BesluitTypePluginOptions;
    besluitTopicOptions?: BesluitTopicPluginOptions;
    besluitTargetGroupOptions?: BesluitTargetGroupPluginOptions;
    requireBesluitType?: boolean;
  };
  Blocks: {
    default: [
      {
        BesluitType: WithBoundArgs<
          typeof BesluitTypeField,
          | 'types'
          | 'selected'
          | 'onChange'
          | 'isError'
          | 'required'
          | 'renderInPlace'
          | 'disabled'
        >;
        BesluitTopic: WithBoundArgs<
          typeof BesluitTopicField,
          | 'topics'
          | 'selected'
          | 'onChange'
          | 'isError'
          | 'renderInPlace'
          | 'disabled'
        >;
        BesluitTargetGroup: WithBoundArgs<
          typeof BesluitTargetGroupField,
          | 'targetGroups'
          | 'selected'
          | 'onChange'
          | 'isError'
          | 'renderInPlace'
          | 'disabled'
        >;
        selectedTypeInstance: BesluitTypeInstance | undefined;
        selectedTopics: BesluitTopic[] | undefined;
        selectedTargetGroups: BesluitTargetGroup[] | undefined;
      },
    ];
  };
}

export default class DocumentInformationTab extends Component<Sig> {
  @service declare intl: IntlService;

  get controller() {
    return this.args.controller;
  }

  get hasBesluit() {
    return !!getCurrentBesluitRange(this.controller);
  }

  // default is true
  get requireBesluitType() {
    return this.args.requireBesluitType !== false && this.hasBesluit;
  }

  get currentTypeInstance(): BesluitTypeInstance | undefined {
    const types = this.types.resolved;
    if (!types) {
      return;
    }
    return (
      checkBesluitTypeInstance(this.controller.mainEditorState, types) ||
      undefined
    );
  }

  get selectedTypeInstance(): BesluitTypeInstance | undefined {
    return this.currentTypeInstance;
  }

  get currentTopics(): BesluitTopic[] | undefined {
    const topics = this.topics.resolved;
    const uris = extractBesluitTopicUris(this.controller);
    if (!topics || !uris.length) {
      return;
    }
    return topics.filter((topic) => uris.includes(topic.uri));
  }

  get selectedTopics(): BesluitTopic[] | undefined {
    return this.currentTopics;
  }

  get currentTargetGroups(): BesluitTargetGroup[] | undefined {
    const targetGroups = this.targetGroups.resolved;
    const uris = extractBesluitTargetGroupUris(this.controller);
    if (!targetGroups || !uris.length) {
      return;
    }
    return targetGroups.filter((topic) => uris.includes(topic.uri));
  }

  get selectedTargetGroups(): BesluitTargetGroup[] | undefined {
    return this.currentTargetGroups;
  }

  @cached
  get typesPromise() {
    if (!this.args.besluitTypeOptions) {
      throw new Error(
        '`@besluitTypeOptions` argument of `DocumentInformationTab` component is not configured',
      );
    }
    return fetchBesluitTypes(
      this.args.besluitTypeOptions.classificatieUri,
      this.args.besluitTypeOptions.endpoint,
    );
  }

  get types() {
    return getPromiseState(this.typesPromise);
  }

  @cached
  get topicsPromise() {
    if (!this.args.besluitTopicOptions) {
      throw new Error(
        '`@besluitTopicOptions` argument of `DocumentInformationTab` component is not configured',
      );
    }
    return fetchBesluitTopics({
      config: { endpoint: this.args.besluitTopicOptions.endpoint },
    }).then((res) => res.topics);
  }

  get topics() {
    return getPromiseState(this.topicsPromise);
  }

  @cached
  get targetGroupsPromise() {
    if (!this.args.besluitTargetGroupOptions) {
      throw new Error(
        '`@besluitTargetGroupOptions` argument of `DocumentInformationTab` component is not configured',
      );
    }
    return fetchBesluitTargetGroups({
      config: this.args.besluitTargetGroupOptions,
    });
  }

  get targetGroups() {
    return getPromiseState(this.targetGroupsPromise);
  }

  updateDocumentBesluitType = (type: BesluitTypeInstance) => {
    this.controller.doCommand((state, dispatch) => {
      if (!type || !dispatch) {
        return false;
      }
      const { result, transaction } = setBesluitType(
        state,
        type,
        !isValidTypeChoice(type),
      );
      if (result.every((ok) => ok)) {
        dispatch(transaction);
        return true;
      }
      return false;
    });
  };

  updateDocumentTopic = (selectedTopic: BesluitTopic[]) => {
    const resource = getCurrentBesluitURI(this.controller);
    if (resource && selectedTopic) {
      this.controller.doCommand(
        updateBesluitTopicResource({
          resource,
          previousTopics: extractBesluitTopicUris(this.controller),
          newTopics: selectedTopic,
        }),
        {
          view: this.controller.mainEditorView,
        },
      );
    }
  };

  updateDocumentTargetGroups = (selectedTargetGroups: BesluitTargetGroup[]) => {
    this.controller.doCommand((state, dispatch) => {
      if (!selectedTargetGroups || !dispatch) {
        return false;
      }
      const { result, transaction } = setBesluitTargetGroups(
        state,
        selectedTargetGroups,
      );
      if (result.every((ok) => ok)) {
        dispatch(transaction);
        return true;
      }
      return false;
    });
  };

  <template>
    <form class='au-c-form'>
      {{yield
        (hash
          BesluitType=(component
            BesluitTypeField
            types=this.types.resolved
            selected=this.selectedTypeInstance
            onChange=this.updateDocumentBesluitType
            isError=(toBool this.types.error)
            required=this.requireBesluitType
            renderInPlace=false
            disabled=(not this.hasBesluit)
            incompleteTypeWarningSkin='error'
          )
          BesluitTopic=(component
            BesluitTopicField
            topics=this.topics.resolved
            selected=this.selectedTopics
            onChange=this.updateDocumentTopic
            isError=(toBool this.topics.error)
            renderInPlace=false
            disabled=(not this.hasBesluit)
          )
          BesluitTargetGroup=(component
            BesluitTargetGroupField
            targetGroups=this.targetGroups.resolved
            selected=this.selectedTargetGroups
            onChange=this.updateDocumentTargetGroups
            isError=(toBool this.targetGroups.error)
            renderInPlace=false
            disabled=(not this.hasBesluit)
          )
          selectedTypeInstance=this.selectedTypeInstance
          selectedTopics=this.selectedTopics
          selectedTargetGroups=this.selectedTargetGroups
        )
      }}
    </form>
  </template>
}

export const documentInformationTab = ({
  requireBesluitType,
  besluitTopicOptions,
  besluitTypeOptions,
  besluitTargetGroupOptions,
}: {
  requireBesluitType?: boolean;
  besluitTypeOptions?: BesluitTypePluginOptions;
  besluitTopicOptions?: BesluitTopicPluginOptions;
  besluitTargetGroupOptions?: BesluitTargetGroupPluginOptions;
}): EditorTab => ({
  title: 'Documentinformatie',
  icon: TagIcon,
  panelContent: <template>
    <DocumentInformationTab
      @requireBesluitType={{requireBesluitType}}
      @besluitTopicOptions={{besluitTopicOptions}}
      @besluitTypeOptions={{besluitTypeOptions}}
      @besluitTargetGroupOptions={{besluitTargetGroupOptions}}
      @controller={{@controller}}
      as |DIT|
    >
      <DIT.BesluitType />
      <DIT.BesluitTopic />
      <DIT.BesluitTargetGroup />
    </DocumentInformationTab>
  </template> satisfies TOC<{
    Args: { controller: SayController };
  }>,
});
