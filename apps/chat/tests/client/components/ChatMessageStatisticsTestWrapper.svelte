<script lang="ts">
	import * as Tooltip from '@origin-corps-team/transformers-ui/ui/tooltip';
	import ChatMessageStatistics from '#lib/components/app/chat/ChatMessages/ChatMessageStatistics/ChatMessageStatistics.svelte';
	import type { ComponentProps } from 'svelte';

	let props: ComponentProps<typeof ChatMessageStatistics> = $props();
</script>

<Tooltip.Provider>
	<ChatMessageStatistics {...props} />
</Tooltip.Provider>
