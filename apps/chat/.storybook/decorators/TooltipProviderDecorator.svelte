<script lang="ts">
	import * as Tooltip from '@origin-corps-team/transformers-ui/ui/tooltip';

	interface Props {
		children: any;
	}

	let { children }: Props = $props();
</script>

<Tooltip.Provider>
	{@render children()}
</Tooltip.Provider>
