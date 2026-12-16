<script lang="ts">
	import QuantizeManager from '#lib/components/app/quantize/QuantizeManager.svelte';
	import { APP_NAME } from '#lib/constants/index.ts';
</script>

<svelte:head>
	<title>Quantize - {APP_NAME}</title>
</svelte:head>

<div
	class="mx-auto flex h-dvh w-full max-w-7xl flex-col gap-6 overflow-y-auto px-4 pt-(--page-top) pb-8 md:px-8 md:pt-6"
>
	<div class="flex items-start gap-4">
		<div class="flex min-w-0 flex-col gap-1">
			<h1 class="text-heading tracking-tight">Quantize</h1>

			<p class="text-body-sm text-muted-foreground">
				Re-encode a model file into another format of the engine's ladder.
			</p>
		</div>
	</div>

	<QuantizeManager />
</div>
