import IntlService from 'ember-intl/services/intl';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { AddIcon } from '@appuniversum/ember-appuniversum/components/icons/add';
import { insertStructure } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/structure-plugin/commands/insert-structure';
import {
  structureTypes,
  type StructurePluginOptions,
  type StructureType,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/structure-plugin/structure-types';
import { capitalize } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/strings';

export type ArticleStructureEntriesOptions = {
  intl: IntlService;
  options: StructurePluginOptions;
};

const structureTypeKeywords: Record<StructureType, string[]> = {
  title: ['titel'],
  chapter: ['hoofdstuk'],
  section: ['afdeling'],
  subsection: ['onderafdeling'],
  article: ['artikel'],
  paragraph: ['paragraaf'],
};

export const insertArticleStructures = ({
  intl,
  options,
}: ArticleStructureEntriesOptions): InsertPaneAction[] => {
  const uriGenerator = options.uriGenerator ?? 'uuid4';

  return structureTypes.map((structureType) => {
    const structureName = intl
      .t(`structure-plugin.types.${structureType}`)
      .toLocaleLowerCase();
    const command = insertStructure(structureType, uriGenerator);

    return {
      type: 'action',
      label: capitalize(intl.t('structure-plugin.insert', { structureName })),
      icon: AddIcon,
      keywords: [
        'structure',
        'structuur',
        'insert',
        'invoegen',
        structureType,
        structureName,
        ...structureTypeKeywords[structureType],
      ],
      onClick: (controller: SayController) => {
        controller.doCommand(command, { view: controller.mainEditorView });
        controller.focus();
      },
      disabled: (controller: SayController) =>
        !controller.checkCommand(command, {
          view: controller.mainEditorView,
        }),
    } satisfies InsertPaneAction;
  });
};
