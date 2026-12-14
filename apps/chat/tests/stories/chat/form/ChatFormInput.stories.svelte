<script lang="ts" module>
	import { SERVER_HOME } from './fixtures';
	import { defineMeta } from '@storybook/addon-svelte-csf';
	import ChatFormInput from '#lib/components/app/chat/ChatForm/ChatFormInput/ChatFormInput.svelte';
	import StateGallery from '$transformers-ui-stories/helpers/StateGallery.svelte';
	import StateGalleryItem from '$transformers-ui-stories/helpers/StateGalleryItem.svelte';

	const { Story } = defineMeta({
		component: ChatFormInput,
		parameters: {
			layout: 'centered'
		},
		title: 'Transformers Chat/Chat/ChatForm/ChatFormInput'
	});

	const common = {
		class: 'w-full px-5 py-1.5',
		placeholder: 'Type a message...'
	};

	const multilineValue =
		'Explain how the KV cache works in transformers.\nKeep it short, and list the main flags that change its size.';

	const mentionValue = `Summarize [README.md](file://${SERVER_HOME}/transformers/README.md) and [chat](file://${SERVER_HOME}/transformers/ui/apps/chat/) please`;
</script>

<Story asChild name="States">
	<StateGallery columns={2}>
		<StateGalleryItem label="Empty" note="placeholder">
			<ChatFormInput {...common} />
		</StateGalleryItem>

		<StateGalleryItem label="Multiline text">
			<ChatFormInput {...common} value={multilineValue} />
		</StateGalleryItem>

		<StateGalleryItem label="Disabled">
			<ChatFormInput {...common} disabled value="Waiting for the model to load" />
		</StateGalleryItem>

		<StateGalleryItem label="Code span">
			<ChatFormInput {...common} value="Why does `npm run check` fail after `npm install`?" />
		</StateGalleryItem>

		<StateGalleryItem label="File mentions">
			<ChatFormInput {...common} value={mentionValue} />
		</StateGalleryItem>
	</StateGallery>
</Story>
