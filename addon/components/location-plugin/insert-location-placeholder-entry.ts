import IntlService from 'ember-intl/services/intl';
import { v4 as uuidv4 } from 'uuid';
import { NodeSelection } from '@lblod/ember-rdfa-editor';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import type { LocationPluginConfig } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/node';
import { replaceSelectionWithLocation } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/_private/utils/node-utils';
import { LocationMapIcon } from '@lblod/ember-rdfa-editor-lblod-plugins/components/_private/appuniversum-icons';

export type InsertLocationPlaceholderEntryOptions = {
  intl: IntlService;
  config: LocationPluginConfig;
  templateMode?: boolean;
};

export const insertLocationPlaceholder = ({
  intl,
  config,
  templateMode,
}: InsertLocationPlaceholderEntryOptions): InsertPaneAction => ({
  type: 'action',
  label: intl.t('location-plugin.insert-placeholder'),
  icon: LocationMapIcon,
  keywords: [
    'location',
    'locatie',
    'plaats',
    'address',
    'adres',
    'placeholder',
  ],
  onClick: (controller) => {
    const uri = `http://data.lblod.info/variables/${
      templateMode ? '--ref-uuid4-' : ''
    }${uuidv4()}`;
    replaceSelectionWithLocation({
      controller,
      subject: uri,
      subjectTypes: config.subjectTypesToLinkTo,
      explicitSubjectToLinkTo: config.explicitSubjectToLinkTo,
    });
  },
  disabled: (controller) => {
    const { selection, schema } = controller.activeEditorState;
    const selectedLocationNode =
      selection instanceof NodeSelection &&
      selection.node.type === schema.nodes.oslo_location;
    return (
      !controller.activeEditorView.props.nodeViews?.oslo_location ||
      selectedLocationNode
    );
  },
});
