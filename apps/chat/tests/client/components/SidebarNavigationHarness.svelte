<script lang="ts">
	import * as Tooltip from '@origin-corps-team/transformers-ui/ui/tooltip';
	import SidebarNavigation from '#lib/components/app/navigation/SidebarNavigation/SidebarNavigation.svelte';
</script>

<!-- the sidebar with the tooltip provider +layout.svelte gives it -->
<Tooltip.Provider>
	<SidebarNavigation />
</Tooltip.Provider>
