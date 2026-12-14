<!--
	Transformers UI's ModelOrgAvatar, shown only while the Hub metadata setting is on.
-->
<script lang="ts">
	import { ModelOrgAvatar as TransformersUiModelOrgAvatar } from '@origin-corps-team/transformers-ui/models';
	import { HuggingFaceService } from '#lib/services/index.ts';
	import type { ComponentProps } from 'svelte';

	let props: ComponentProps<typeof TransformersUiModelOrgAvatar> = $props();

	// With the Hub metadata setting off there is nothing to fetch and nothing to
	// show: the avatar is hidden entirely instead of falling back to a monogram.
	let hubEnabled = $derived(HuggingFaceService.isEnabled());
</script>

{#if hubEnabled}
	<TransformersUiModelOrgAvatar {...props} />
{/if}
