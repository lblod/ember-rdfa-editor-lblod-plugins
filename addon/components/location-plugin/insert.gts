import Component from '@glimmer/component';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import not from 'ember-truth-helpers/helpers/not';
import IntlService from 'ember-intl/services/intl';
import t from 'ember-intl/helpers/t';
import { trackedReset } from 'tracked-toolbox';
import { v4 as uuidv4 } from 'uuid';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import AuModal from '@appuniversum/ember-appuniversum/components/au-modal';
import AuLoader from '@appuniversum/ember-appuniversum/components/au-loader';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import { NodeSelection, SayController } from '@lblod/ember-rdfa-editor';
import { ResolvedPNode } from '@lblod/ember-rdfa-editor/utils/_private/types';

import { Address } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/utils/address-helpers';
import {
  Area,
  convertWGS84CoordsToLambert,
  GeoPos,
  type GlobalCoordinates,
  Place,
  Point,
  Polygon,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/utils/geo-helpers';
import { type LocationPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/node';
import { NodeContentsUtils } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/node-contents';
import Edit from './edit';
import LocationMap, {
  SUPPORTED_LOCATION_TYPES,
  type LocationType,
} from './map';
import { replaceSelectionWithLocation } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/_private/utils/node-utils';
import type { Option } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/option';
import {
  closeLocationModal,
  getLocationModalsPluginState,
  openLocationModal,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin';
import { replaceLocationCommand } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/utils/replace-location';
import { InsertPaneButton } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { LocationMapIcon } from '@lblod/ember-rdfa-editor-lblod-plugins/components/_private/appuniversum-icons';

export type CurrentLocation = Address | GlobalCoordinates | undefined;

function updateFromNode<T extends Address | Place | Area, R>(
  Class: new (...args: never[]) => T,
  extractFunc: (current: T) => R,
  defaultValue?: R,
) {
  return (component: LocationPluginInsertComponent): R | undefined => {
    const curLocation = component.selectedLocationNode?.value.attrs.value as
      | Address
      | Area
      | Place
      | null;
    return curLocation instanceof Class
      ? extractFunc(curLocation)
      : defaultValue;
  };
}

export interface Signature {
  Args: {
    controller: SayController;
    config: LocationPluginConfig;
    defaultMunicipality?: Option<string>;
    templateMode?: boolean;
    locationTypes?: LocationType[];
    /**
     * TODO: remove this option once the modal has been reworked and the UX of the button
     * has settled
     */
    insertPlaceholder?: boolean;
    useInsertPaneButton?: boolean;
  };
  Element: HTMLButtonElement | HTMLLIElement;
}

export default class LocationPluginInsertComponent extends Component<Signature> {
  @service declare intl: IntlService;
  @tracked chosenPoint: GeoPos | undefined;
  @tracked isLoading = false;

  constructor(owner: unknown, args: Signature['Args']) {
    super(owner, args);
    const unsupportedLocationType = this.args.locationTypes?.find(
      (locationType) => !SUPPORTED_LOCATION_TYPES.includes(locationType),
    );
    if (unsupportedLocationType) {
      throw new Error(
        `${unsupportedLocationType} is not supported. Supported location types are ${SUPPORTED_LOCATION_TYPES.join(
          ', ',
        )}`,
      );
    }
  }

  get locationTypes() {
    return this.args.locationTypes ?? SUPPORTED_LOCATION_TYPES;
  }

  @trackedReset({
    memo: 'modalOpen',
    update: updateFromNode(Address, (address) => address),
  })
  addressToInsert?: Address;

  @trackedReset({
    memo: 'modalOpen',
    update: updateFromNode(Place, (place) => place.location.location),
  })
  savedLocation: GeoPos | undefined;

  @trackedReset({
    memo: 'modalOpen',
    update(component: LocationPluginInsertComponent) {
      return (
        updateFromNode(Place, (place) => place.name)(component) ??
        updateFromNode(Area, (area) => area.name, '')(component)
      );
    },
  })
  placeName: string = '';

  @trackedReset({
    memo: 'modalOpen',
    update: updateFromNode(Area, (area) => area.shape.locations),
  })
  savedArea: GeoPos[] | undefined;

  @trackedReset({
    memo: 'controller.activeEditorState',
    update(component: LocationPluginInsertComponent) {
      const { selection, schema } = component.controller.activeEditorState;
      if (
        selection instanceof NodeSelection &&
        selection.node.type === schema.nodes.oslo_location
      ) {
        return { value: selection.node, pos: selection.from };
      }
      return null;
    },
  })
  selectedLocationNode: ResolvedPNode | null = null;

  get controller() {
    return this.args.controller;
  }

  get nodeContentsUtils() {
    return new NodeContentsUtils(this.args.config);
  }

  get documentLanguage() {
    return this.controller.documentLanguage;
  }

  get modalTitle() {
    return this.selectedLocationNode
      ? this.intl.t('location-plugin.modal.edit')
      : this.intl.t('location-plugin.modal.insert');
  }

  get canInsert() {
    // trackedReset only actually resets any values if the values are used somewhere. Since we're
    // not actually rendering anything inside the modal if this.modalOpen is false, we need to use
    // these values somewhere outside of the modal contents block.
    this.addressToInsert;
    this.placeName;
    this.savedLocation;
    this.savedArea;
    this.locationType;
    return !!this.controller.activeEditorView.props.nodeViews?.oslo_location;
  }

  get disableConfirm() {
    switch (this.locationType) {
      case 'place':
        return !this.placeName || !this.chosenPoint;
      case 'address':
        return !this.addressToInsert;
      default:
        return !this.placeName || !this.savedArea;
    }
  }

  get modalOpen() {
    return getLocationModalsPluginState(this.controller.activeEditorState)
      ?.modalOpen;
  }

  @action
  setLocationType(type: LocationType) {
    openLocationModal(this.controller.activeEditorView, type);
  }

  get locationType(): LocationType {
    return (
      // If the modal was not opened trough the context actions, this will be null
      getLocationModalsPluginState(this.controller.activeEditorState)
        ?.locationType ??
      updateFromNode<Place, 'place'>(Place, () => 'place')(this) ??
      updateFromNode<Area, 'area'>(Area, () => 'area')(this) ??
      updateFromNode<Address, 'address'>(Address, () => 'address')(this) ??
      this.locationTypes[0]
    );
  }

  @action
  setChosenPoint(point: GlobalCoordinates) {
    this.chosenPoint = {
      lambert: convertWGS84CoordsToLambert(point),
      global: point,
    };
  }

  @action
  setPlaceName(name: string) {
    this.placeName = name;
  }

  @action
  closeModal() {
    this.chosenPoint = undefined;
    closeLocationModal(this.controller.activeEditorView);
  }

  get insertPlaceholder() {
    return this.args.insertPlaceholder ?? false;
  }
  @action
  insertOrEditAddress() {
    // TODO: remove this logic once the whole modal redesign is through and we settled on
    // the UX of this button
    if (this.selectedLocationNode ?? !this.insertPlaceholder) {
      openLocationModal(this.controller.activeEditorView, 'address');
    } else {
      const uri = `http://data.lblod.info/variables/${
        this.args.templateMode ? '--ref-uuid4-' : ''
      }${uuidv4()}`;
      replaceSelectionWithLocation({
        controller: this.controller,
        subject: uri,
        subjectTypes: this.args.config.subjectTypesToLinkTo,
        explicitSubjectToLinkTo: this.args.config.explicitSubjectToLinkTo,
      });
    }
  }

  @action
  setIsLoading(isLoading: boolean) {
    this.isLoading = isLoading;
  }

  @action
  setAddressToInsert(address: Address) {
    this.addressToInsert = address;
  }

  @action
  setArea(vertices: GlobalCoordinates[]) {
    this.savedArea = vertices.map((vertex) => ({
      global: vertex,
      lambert: convertWGS84CoordsToLambert(vertex),
    }));
  }

  @action
  confirmLocation() {
    let toInsert: Address | Place | Area | undefined;
    if (this.locationType === 'address' && this.addressToInsert) {
      toInsert = this.addressToInsert;
    } else if (
      this.locationType === 'place' &&
      this.chosenPoint?.global &&
      this.placeName
    ) {
      toInsert = new Place({
        uri: this.nodeContentsUtils.fallbackPlaceUri(),
        name: this.placeName,
        location: new Point({
          uri: this.nodeContentsUtils.fallbackGeometryUri(),
          location: {
            lambert: convertWGS84CoordsToLambert(this.chosenPoint.global),
            global: this.chosenPoint?.global,
          },
        }),
      });
      this.chosenPoint = undefined;
    } else if (
      this.locationType === 'area' &&
      this.savedArea &&
      this.placeName
    ) {
      toInsert = new Area({
        uri: this.nodeContentsUtils.fallbackPlaceUri(),
        name: this.placeName,
        shape: new Polygon({
          uri: this.nodeContentsUtils.fallbackGeometryUri(),
          locations: this.savedArea,
        }),
      });
    }
    if (!toInsert) return;

    closeLocationModal(this.controller.activeEditorView);
    if (this.selectedLocationNode) {
      replaceLocationCommand(this.selectedLocationNode, toInsert)(
        this.controller.activeEditorState,
        this.controller.activeEditorView.dispatch,
      );
    } else {
      // Insert
      replaceSelectionWithLocation({
        controller: this.controller,
        subject: toInsert.uri,
        toInsert,
        subjectTypes: this.args.config.subjectTypesToLinkTo,
        explicitSubjectToLinkTo: this.args.config.explicitSubjectToLinkTo,
      });
    }
  }

  <template>
    {{#if @useInsertPaneButton}}
      <InsertPaneButton
        @icon={{LocationMapIcon}}
        {{on 'click' this.insertOrEditAddress}}
        disabled={{not this.canInsert}}
      >
        {{#if this.selectedLocationNode}}
          {{t 'location-plugin.modal.edit'}}
        {{else}}
          {{t 'location-plugin.modal.insert'}}
        {{/if}}
      </InsertPaneButton>
    {{else}}
      <li class='au-c-list__item' ...attributes>
        <AuButton
          @icon={{AddIcon}}
          @iconAlignment='left'
          @skin='link'
          {{on 'click' this.insertOrEditAddress}}
          @disabled={{not this.canInsert}}
        >
          {{#if this.selectedLocationNode}}
            {{t 'location-plugin.modal.edit'}}
          {{else}}
            {{t 'location-plugin.modal.insert'}}
          {{/if}}
        </AuButton>
      </li>
    {{/if}}
    <AuModal
      class='location-modal'
      @modalOpen={{this.modalOpen}}
      @closeModal={{this.closeModal}}
      @title={{this.modalTitle}}
      @size='large'
      as |modal|
    >
      <modal.Body>
        <div class='au-o-grid au-o-grid--tiny'>
          <div class='edit-form au-o-grid__item au-u-1-2@small'>
            <Edit
              @locationType={{this.locationType}}
              @setLocationType={{this.setLocationType}}
              @locationTypes={{this.locationTypes}}
              @selectedLocationNode={{this.selectedLocationNode}}
              @setAddressToInsert={{this.setAddressToInsert}}
              @setIsLoading={{this.setIsLoading}}
              @defaultMunicipality={{@defaultMunicipality}}
              @placeName={{this.placeName}}
              @setPlaceName={{this.setPlaceName}}
              @nodeContentsUtils={{this.nodeContentsUtils}}
            />
          </div>
          <LocationMap
            class='au-o-grid__item au-u-1-2@small au-o-box-large'
            @address={{this.addressToInsert}}
            @locationType={{this.locationType}}
            @location={{this.chosenPoint}}
            @existingLocation={{this.savedLocation}}
            @setLocation={{this.setChosenPoint}}
            @existingArea={{this.savedArea}}
            @setArea={{this.setArea}}
          />
        </div>
      </modal.Body>
      <modal.Footer>
        <AuButton
          @disabled={{this.disableConfirm}}
          {{on 'click' this.confirmLocation}}
        >
          {{#if this.isLoading}}
            <AuLoader @hideMessage={{true}} @inline={{true}}>
              {{t 'common.search.loading'}}
            </AuLoader>
          {{else}}
            {{t 'location-plugin.modal.confirm'}}
          {{/if}}
        </AuButton>
      </modal.Footer>
    </AuModal>
  </template>
}
