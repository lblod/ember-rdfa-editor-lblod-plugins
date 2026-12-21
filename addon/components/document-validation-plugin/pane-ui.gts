import Component from '@glimmer/component';
import { SayController } from '@lblod/ember-rdfa-editor';
import AuCard from '@appuniversum/ember-appuniversum/components/au-card';
import { documentValidationPluginKey } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-validation-plugin';
import AuIcon from '@appuniversum/ember-appuniversum/components/au-icon';
import { CloseFilledIcon } from '@appuniversum/ember-appuniversum/components/icons/close-filled';
import { AlertTriangleIcon } from '@appuniversum/ember-appuniversum/components/icons/alert-triangle';
import { PlusIcon } from '@appuniversum/ember-appuniversum/components/icons/plus';
import { selectNodeBySubject } from '@lblod/ember-rdfa-editor/commands/_private/rdfa-commands/select-node-by-subject';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import { EnvelopeIcon } from '@appuniversum/ember-appuniversum/components/icons/envelope';
import { ExternalLinkIcon } from '@appuniversum/ember-appuniversum/components/icons/external-link';
import t from 'ember-intl/helpers/t';
import { eq, not, or } from 'ember-truth-helpers';
import ValidationReport from 'rdf-validate-shacl/src/validation-report';
import { CircleInfoIcon } from '@appuniversum/ember-appuniversum/components/icons/circle-info';
import { SettingsIcon } from '@appuniversum/ember-appuniversum/components/icons/settings';
import { tracked } from '@glimmer/tracking';
import AuModal from '@appuniversum/ember-appuniversum/components/au-modal';
import AuHeading from '@appuniversum/ember-appuniversum/components/au-heading';
import { RenewIcon } from '@appuniversum/ember-appuniversum/components/icons/renew';
import { CheckIcon } from '@appuniversum/ember-appuniversum/components/icons/check';
import { action } from '@ember/object';

interface Sig {
  Args: {
    controller: SayController;
    enableDeveloperInfo?: boolean;
    showRulesWithoutErrors?: boolean;
  };
}

type ExtractWithKey<T, K extends PropertyKey> = T extends Record<K, unknown>
  ? T
  : never;

function hasProperty<
  O extends object = object,
  K extends PropertyKey = PropertyKey,
>(obj: O, key: K): obj is ExtractWithKey<O, K> {
  return key in obj;
}

export default class DocumentValidationPaneUICard extends Component<Sig> {
  @tracked developerModalOpen = false;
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
  get controller() {
    return this.args.controller;
  }
  get validationState() {
    const state = documentValidationPluginKey.getState(
      this.controller.mainEditorState,
    );
    if (!state) {
      console.warn(
        'DocumentValidationPluginCard needs the documentValidation plugin to function. Is it configured?',
      );
      return undefined;
    }
    return state;
  }
  get documentValidationErrors() {
    if (!this.validationState) return [];

    const { propertiesWithErrors, rules } = this.validationState;
    if (!propertiesWithErrors) return undefined;

    const documentValidationErrors = propertiesWithErrors.map((property) => {
      const rule = rules.find((rule) => property?.shape === rule.shaclRule);
      const level = rule?.level ?? 'warning';
      if (rule && 'violations' in rule) {
        const rulePerConstraint = rule.violations[property?.constraint];
        return {
          ...property,
          rule: rulePerConstraint,
          level,
        };
      } else {
        return {
          ...property,
          rule: rule,
          level,
        };
      }
    });
    const criticality: Record<string, number> = {
      error: 0,
      warning: 1,
      info: 2,
    };
    return documentValidationErrors.sort(
      (a, b) => criticality[a.level] - criticality[b.level],
    );
  }
  goToSubject = (subject: string) => {
    this.controller.doCommand(selectNodeBySubject({ subject }), {
      view: this.controller.mainEditorView,
    });
    this.controller.focus();
    if (this.developerModalOpen) {
      this.developerModalOpen = false;
    }
  };

  doActionAndTriggerValidation = async (
    action: (controller: SayController, report: ValidationReport) => void,
  ) => {
    action(this.controller, this.validationState?.report as ValidationReport);
    const pluginState = documentValidationPluginKey.getState(
      this.controller.mainEditorView.state,
    );
    if (!pluginState) return;
    const { validationCallback } = pluginState;
    await validationCallback(
      this.controller.mainEditorView,
      this.controller.htmlContent,
    );
  };

  oldVal: typeof this.documentValidationErrors;

  dedupeDocumentValidationErrors = (
    val: typeof this.documentValidationErrors,
  ) => {
    if (this.compareDocumentValidationErrors(val, this.oldVal)) {
      return this.oldVal;
    } else {
      this.oldVal = val;
      return val;
    }
  };

  compareDocumentValidationErrors = (
    val1: typeof this.documentValidationErrors,
    val2: typeof this.documentValidationErrors,
  ) => {
    if (!val1?.length) return false;
    if (val1.length !== val2?.length) return false;
    for (let i = 0; i < val1.length; i++) {
      if (
        !val1 ||
        !val2 ||
        !val1[i] ||
        !val2[i] ||
        val1[i].shape !== val2[i].shape
      )
        return false;
    }
    return true;
  };
  openDeveloperModal = (event: Event) => {
    this.developerModalOpen = true;
    event.stopPropagation();
  };
  closeDeveloperModal = () => {
    this.developerModalOpen = false;
  };

  get formattedValidationResult() {
    return this.validationState?.report?.results.map((result) => ({
      focusNode: result.focusNode?.value,
      path: result.path?.value,
      severity: result.severity?.value,
      sourceConstraintComponent: result.sourceConstraintComponent?.value,
      sourceShape: result.sourceShape?.value,
      value: result.value?.value,
    }));
  }

  get hasRunValidation() {
    return Boolean(this.validationState?.report);
  }
  get propertiesWithoutErrors() {
    if (!this.validationState) return [];
    const { propertiesWithoutErrors } = this.validationState;
    return propertiesWithoutErrors;
  }

  <template>
    {{#if (or this.documentValidationErrors (not this.hasRunValidation))}}
      <AuButton
        @skin='link'
        @icon={{RenewIcon}}
        {{on 'click' this.validateDocument}}
      >
        {{t 'document-validation-plugin.validate-button'}}
      </AuButton>
      {{#if @enableDeveloperInfo}}
        <AuButton
          @icon={{SettingsIcon}}
          @iconAlignment='left'
          @skin='link'
          {{on 'click' this.openDeveloperModal}}
        />
      {{/if}}
    {{/if}}
    <div class='document-validation-plugin--width-full'>
      {{#each
        (this.dedupeDocumentValidationErrors this.documentValidationErrors)
        as |error|
      }}
        <div
          class='say-document-validation__rule-violation say-document-validation__rule-violation--{{error.level}}
            au-u-flex au-u-padding-small au-u-margin-bottom-small'
        >
          <div class='au-u-margin-right-small'>
            <AuIcon
              @icon={{if
                (eq error.level 'error')
                CloseFilledIcon
                (if (eq error.level 'info') CircleInfoIcon AlertTriangleIcon)
              }}
              @ariaHidden={{true}}
              class='say-document-validation__rule-violation-icon'
            />
          </div>
          <div>
            <AuHeading @skin='6'>{{error.message}}
              {{#if error.rule}}
                {{#if (hasProperty error.rule 'helpText')}}
                  <span title={{error.rule.helpText}}>
                    <AuIcon @icon={{CircleInfoIcon}} />
                  </span>
                {{/if}}
              {{/if}}</AuHeading>
            <div>
              <AuButton
                class='au-u-padding-left-none au-u-padding-right-none au-u-flex--start'
                @icon={{ExternalLinkIcon}}
                @skin='link'
                @width='block'
                title={{error.subject}}
                {{on 'click' (fn this.goToSubject error.subject)}}
              >{{t 'document-validation-plugin.see-related-node'}}</AuButton>
              {{#if error.rule}}
                {{#if (hasProperty error.rule 'action')}}
                  <AuButton
                    class='au-u-padding-left-none au-u-padding-right-none au-u-flex--start'
                    @icon={{PlusIcon}}
                    @skin='link'
                    @width='block'
                    title={{error.subject}}
                    {{on
                      'click'
                      (fn this.doActionAndTriggerValidation error.rule.action)
                    }}
                  >{{error.rule.buttonTitle}}</AuButton>
                {{/if}}
                {{#if (hasProperty error.rule 'sendEmailTo')}}
                  <a
                    class='au-c-button au-c-button--link au-u-padding-left-none au-u-padding-right-none au-u-flex--start'
                    href='mailto:{{error.rule.sendEmailTo}}'
                    title={{error.rule.sendEmailTo}}
                  >
                    <AuIcon @icon={{EnvelopeIcon}} @ariaHidden={{true}} />
                    {{t 'document-validation-plugin.send-email'}}
                  </a>
                {{/if}}

              {{/if}}
            </div>
          </div>
        </div>
      {{else}}
        {{#unless @showRulesWithoutErrors}}
          <div class='au-u-flex au-u-flex--vertical-center au-u-flex--column'>
            <p class='au-u-muted au-u-italic'>{{t
                'document-validation-plugin.no-errors-found'
              }}</p>
            <AuButton
              @skin='link'
              @icon={{RenewIcon}}
              {{on 'click' this.validateDocument}}
            >
              {{t 'document-validation-plugin.validate-button'}}
            </AuButton>
          </div>
        {{/unless}}
      {{/each}}
      {{#if @showRulesWithoutErrors}}
        {{#each this.propertiesWithoutErrors as |propertyWithoutError|}}
          <div
            class='say-document-validation__rule-violation say-document-validation__rule-violation--success au-u-flex au-u-padding-small au-u-margin-bottom-small'
          >
            <div class='au-u-margin-right-small'>
              <AuIcon
                @icon={{CheckIcon}}
                @ariaHidden={{true}}
                class='say-document-validation__rule-violation-icon'
              />
            </div>
            <div>
              <AuHeading @skin='6'>{{propertyWithoutError.message}}</AuHeading>
            </div>
          </div>
        {{/each}}
      {{/if}}
    </div>
    {{#if @enableDeveloperInfo}}
      <AuModal
        @title={{t 'document-validation-plugin.developer-modal-title'}}
        @closeModal={{this.closeDeveloperModal}}
        @modalOpen={{this.developerModalOpen}}
        @size='large'
        as |Modal|
      >
        <Modal.Body>
          {{#each this.formattedValidationResult as |result|}}
            <AuCard
              class='au-u-margin say-document-validation__developer-card'
              {{! @glint-ignore: backwards compat with AU v3, remove if not supported anymore}}
              @disableAuContent={{true}}
              as |c|
            >
              <c.content>
                {{! template-lint-disable no-bare-strings }}
                <p>
                  <span class='au-u-bold'>
                    FocusNode:
                  </span>
                  {{result.focusNode}}
                  <AuButton
                    class='au-u-padding-left-none au-u-padding-right-none'
                    @icon={{ExternalLinkIcon}}
                    @skin='link'
                    title={{result.focusNode}}
                    {{on 'click' (fn this.goToSubject result.focusNode)}}
                  >{{t
                      'document-validation-plugin.see-related-node'
                    }}</AuButton>
                </p>
                <p>
                  <span class='au-u-bold'>
                    Path:
                  </span>
                  {{result.path}}
                </p>
                <p>
                  <span class='au-u-bold'>
                    Severity:
                  </span>
                  {{result.severity}}
                </p>
                <p>
                  <span class='au-u-bold'>
                    SourceConstraintComponent:
                  </span>
                  {{result.sourceConstraintComponent}}
                </p>
                <p>
                  <span class='au-u-bold'>
                    SourceShape:
                  </span>
                  {{result.sourceShape}}
                </p>
                <p>
                  <span class='au-u-bold'>
                    Value:
                  </span>
                  {{result.value}}
                </p>
              </c.content>
            </AuCard>
          {{/each}}
        </Modal.Body>
        <Modal.Footer>
          <AuButton {{on 'click' this.closeDeveloperModal}}>{{t
              'document-validation-plugin.developer-modal-button'
            }}</AuButton>
        </Modal.Footer>
      </AuModal>
    {{/if}}
  </template>
}
