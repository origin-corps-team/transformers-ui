<script lang="ts" module>
	import StateGallery from '../helpers/StateGallery.svelte';
	import StateGalleryItem from '../helpers/StateGalleryItem.svelte';
	import { defineMeta } from '@storybook/addon-svelte-csf';
	import { ModelOrgAvatar } from '@origin-corps-team/transformers-ui/models';

	// the maker's Hugging Face avatar, with the quantizer's in the corner when someone else published the GGUF; an
	// org with no avatar falls back to its initial on a hue of its own
	const { Story } = defineMeta({
		component: ModelOrgAvatar,
		parameters: {
			layout: 'centered'
		},
		title: 'Transformers UI/Models/ModelOrgAvatar'
	});
</script>

<Story asChild name="Default">
	<StateGallery columns={4} minItemWidth="8rem">
		<StateGalleryItem label="maker">
			<ModelOrgAvatar org="google" />
		</StateGalleryItem>

		<StateGalleryItem label="maker and quantizer">
			<ModelOrgAvatar org="Qwen" quantOrg="origin-corps-team" />
		</StateGalleryItem>

		<StateGalleryItem label="inverted in dark" note="a dark mark on transparent">
			<ModelOrgAvatar org="openai" quantOrg="origin-corps-team" />
		</StateGalleryItem>

		<StateGalleryItem label="no avatar" note="the monogram">
			<ModelOrgAvatar org="no-such-org-on-the-hub" />
		</StateGalleryItem>

		<StateGalleryItem label="small" note="in a list row">
			<ModelOrgAvatar org="LiquidAI" quantOrg="origin-corps-team" quantSize="size-3" size="size-5" />
		</StateGalleryItem>

		<StateGalleryItem label="large" note="in a model's header">
			<ModelOrgAvatar
				org="mistralai"
				quantOrg="origin-corps-team"
				quantPositionClass="-bottom-1.5 -right-1.5"
				quantSize="size-6"
				size="size-12"
			/>
		</StateGalleryItem>
	</StateGallery>
</Story>
