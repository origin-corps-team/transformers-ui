<script lang="ts" module>
	import { defineMeta } from '@storybook/addon-svelte-csf';
	import { InputWithSuggestions } from '#lib/components/app/index.ts';
	import StateGallery from '$transformers-ui-stories/helpers/StateGallery.svelte';
	import StateGalleryItem from '$transformers-ui-stories/helpers/StateGalleryItem.svelte';

	// a field with an autocomplete list under it; the caller owns the suggestions and the keys
	const { Story } = defineMeta({
		component: InputWithSuggestions,
		parameters: {
			layout: 'centered'
		},
		title: 'Transformers Chat/Forms/InputWithSuggestions'
	});

	const noop = () => {};
</script>

<Story asChild name="Default">
	<StateGallery columns={3} minItemWidth="16rem">
		<StateGalleryItem label="Idle">
			<InputWithSuggestions
				name="model"
				onBlur={noop}
				onFocus={noop}
				onInput={noop}
				onKeydown={noop}
				onSelectSuggestion={noop}
				value=""
			/>
		</StateGalleryItem>

		<StateGalleryItem label="Suggestions">
			<div class="h-48">
				<InputWithSuggestions
					autocompleteIndex={1}
					isAutocompleteActive
					name="model"
					onBlur={noop}
					onFocus={noop}
					onInput={noop}
					onKeydown={noop}
					onSelectSuggestion={noop}
					suggestions={[
						'google/gemma-3-4b-it-GGUF',
						'origin-corps-team/Qwen3-8B-GGUF',
						'origin-corps-team/gpt-oss-20b-GGUF'
					]}
					value="origin-corps-team/"
				/>
			</div>
		</StateGalleryItem>

		<StateGalleryItem label="Loading">
			<InputWithSuggestions
				isAutocompleteActive
				isLoadingSuggestions
				name="model"
				onBlur={noop}
				onFocus={noop}
				onInput={noop}
				onKeydown={noop}
				onSelectSuggestion={noop}
				value="origin-corps-team/"
			/>
		</StateGalleryItem>
	</StateGallery>
</Story>
