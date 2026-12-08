import { isResourceNode } from '@lblod/ember-rdfa-editor/utils/node-utils';
import Component from '@glimmer/component';

import { SayController } from '@lblod/ember-rdfa-editor';
import { getActiveEditableNode } from '@lblod/ember-rdfa-editor/plugins/editable-node';
import {
  type SnippetListProperties,
  type SnippetPluginConfig,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin';
import { findParentNodeClosestToPos } from '@curvenote/prosemirror-utils';
import { getSnippetListUrisFromNode } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin/utils/rdfa-predicate';
import { ResolvedPNode } from '@lblod/ember-rdfa-editor/utils/_private/types';
import SnippetInsert from './snippet-insert';

interface Sig {
  Args: {
    controller: SayController;
    config: SnippetPluginConfig;
    node?: ResolvedPNode;
    useInsertPaneButton?: boolean;
  };
}

export default class SnippetInsertRdfaComponent extends Component<Sig> {
  get node() {
    return (
      this.args.node ??
      getActiveEditableNode(this.args.controller.activeEditorState)
    );
  }

  get listProperties(): SnippetListProperties | undefined {
    const node = this.node;
    if (!node) {
      return undefined;
    }
    const activeNode = node.value;
    const listUris = getSnippetListUrisFromNode(activeNode);

    if (listUris.length > 0) {
      return {
        listUris,
        placeholderId: activeNode.attrs.placeholderId,
        importedResources: activeNode.attrs.importedResources,
      };
    }

    if (node.pos < 0) {
      return undefined;
    }

    // If active node isn't a snippet list, go up until we find one
    const doc = this.args.controller.mainEditorState.doc;
    const pos = doc.resolve(node.pos);
    let parentNode = findParentNodeClosestToPos(pos, (node) =>
      isResourceNode(node),
    );
    while (parentNode) {
      const listUris = getSnippetListUrisFromNode(parentNode.node);

      if (listUris.length > 0) {
        return {
          listUris,
          placeholderId: parentNode.node.attrs.placeholderId,
          importedResources: parentNode.node.attrs.importedResources,
        };
      }

      parentNode = findParentNodeClosestToPos(
        doc.resolve(parentNode.pos),
        (node) => isResourceNode(node),
      );
    }

    return undefined;
  }

  get allowMultipleSnippets() {
    return this.node?.value.attrs.allowMultipleSnippets as boolean;
  }

  <template>
    <SnippetInsert
      @config={{@config}}
      @controller={{@controller}}
      @listProperties={{this.listProperties}}
      @allowMultipleSnippets={{this.allowMultipleSnippets}}
      @useInsertPaneButton={{@useInsertPaneButton}}
    />
  </template>
}
