<script lang="ts">
	import { Button } from '@origin-corps-team/transformers-ui/ui/button';
	import { Input } from '@origin-corps-team/transformers-ui/ui/input';
	import { Label } from '@origin-corps-team/transformers-ui/ui/label';
	import * as Select from '@origin-corps-team/transformers-ui/ui/select';
	import { CircleAlert, FileOutput, Loader2, Wand2 } from '@lucide/svelte';
	import { API_QUANTIZE, APP_NAME } from '#lib/constants/index.ts';
	import { ModelsService, QuantizeService } from '#lib/services/index.ts';
	import { modelsStore, serverStore } from '#lib/stores/index.ts';
	import type {
		ApiModelDataEntry,
		ApiQuantizeFormat,
		ApiQuantizeResponse
	} from '#lib/types/index.ts';
	import { ApiError, formatFileSize } from '#lib/utils/index.ts';
	import { onMount } from 'svelte';
	import { toast } from 'svelte-sonner';

	// the engine quantizes a file that already sits on the server's machine
	let candidates = $state<ApiModelDataEntry[]>([]);
	let candidatesError = $state<string | null>(null);
	let formats = $state<ApiQuantizeFormat[]>([]);
	let formatsError = $state<string | null>(null);
	let loadingFormats = $state(false);

	let selectedModel = $state('');
	let selectedFormat = $state('');
	let output = $state('');
	let running = $state(false);
	let result = $state<ApiQuantizeResponse | null>(null);

	// a single-model server can only hand back the file it runs: its path is
	// the one quantize input the UI can name for it
	const singleModel = $derived.by(() => {
		if (serverStore.isRouterMode || !serverStore.props?.model_path) return null;

		return {
			id: serverStore.props.model_path,
			label: modelsStore.singleModelName ?? serverStore.props.model_path
		};
	});

	let modelOptions = $derived(
		singleModel
			? [{ id: singleModel.id, label: singleModel.label }]
			: candidates.map((entry) => ({
					id: entry.path,
					label:
						entry.name ??
						ModelsService.parseModelId(entry.id).modelName ??
						entry.id
				}))
	);
	let selectedFormatInfo = $derived(
		formats.find((format) => format.name === selectedFormat) ?? null
	);
	// the format list is the capability probe: an older engine without the
	// route answers 404/405, and the page says so instead of failing on submit
	let serverSupportsQuantize = $derived(formats.length > 0 || formatsError === null);
	let canSubmit = $derived(
		!running && !!selectedModel && !!selectedFormat && serverSupportsQuantize
	);

	function loadModels(): void {
		candidatesError = null;

		if (serverStore.isRouterMode) {
			// router: every model the router can run, listed with its file path
			if (modelsStore.routerModels.length > 0) {
				candidates = modelsStore.routerModels;

				return;
			}

			void modelsStore
				.fetchRouterModels()
				.then(() => (candidates = modelsStore.routerModels ?? []))
				.catch((error) => (candidatesError = messageOf(error)));

			return;
		}

		modelsStore
			.fetch()
			.then(() => (candidates = modelsStore.routerModels ?? []))
			.catch((error) => (candidatesError = messageOf(error)));
	}

	async function loadFormats(): Promise<void> {
		loadingFormats = true;
		formatsError = null;

		try {
			const response = await QuantizeService.formats();

			formats = response.formats;
			// the mid-ladder default is the least surprising pick: quality left, size right
			selectedFormat = formats.find((format) => format.name === 'Q_4')?.name ?? formats[0]?.name ?? '';
		} catch (error) {
			formatsError = messageOf(error);
		} finally {
			loadingFormats = false;
		}
	}

	function messageOf(error: unknown): string {
		if (error instanceof ApiError) return error.message;

		return error instanceof Error ? error.message : String(error);
	}

	async function submit(event: SubmitEvent): Promise<void> {
		event.preventDefault();

		if (!canSubmit) return;

		running = true;
		result = null;

		try {
			result = await QuantizeService.quantize(
				selectedModel,
				selectedFormat,
				output || undefined
			);
			toast.success(`Wrote ${result.output}`);
		} catch (error) {
			toast.error('Quantization failed', { description: messageOf(error) });
		} finally {
			running = false;
		}
	}

	onMount(() => {
		loadModels();
		// the props may still be in flight when the page mounts
		void serverStore.fetch({ background: true }).then(loadModels);
		void loadFormats();
	});
</script>

<form class="mx-auto flex w-full max-w-3xl flex-col gap-6" onsubmit={submit}>
	<section class="flex flex-col gap-3">
		<h2 class="text-label">Input model</h2>

		<p class="text-caption text-muted-foreground">
			The engine re-quantizes a <code class="font-mono">.quant</code> file that already sits on the
			server's machine. {APP_NAME} sends its path, not its bytes.
		</p>

		{#if candidatesError}
			<p class="flex items-center gap-1.5 text-body-sm text-destructive">
				<CircleAlert class="size-icon-sm" />
				{candidatesError}
			</p>
		{:else if modelOptions.length === 0}
			<p class="text-body-sm text-muted-foreground">
				No model files are available to this server. Load a model first, or use a router that
				lists one.
			</p>
		{:else}
			<div class="grid gap-1">
				<Label class="text-muted-foreground" for="quantize-model">Model file</Label>

				<Select.Root bind:value={selectedModel} type="single">
					<Select.Trigger class="w-full" id="quantize-model">
						{modelOptions.find((option) => option.id === selectedModel)?.label ?? 'Pick a model'}
					</Select.Trigger>

					<Select.Content>
						{#each modelOptions as option (option.id)}
							<Select.Item label={option.label} value={option.id}>
								<span class="flex min-w-0 flex-col">
									<span class="truncate">{option.label}</span>
									<span class="truncate font-mono text-caption text-muted-foreground">
										{option.id}
									</span>
								</span>
							</Select.Item>
						{/each}
					</Select.Content>
				</Select.Root>
			</div>
		{/if}
	</section>

	<section class="flex flex-col gap-3">
		<h2 class="text-label">Target format</h2>

		{#if loadingFormats}
			<p class="flex items-center gap-1.5 text-body-sm text-muted-foreground">
				<Loader2 class="size-icon-sm animate-spin" />
				Reading the format ladder...
			</p>
		{:else if formatsError}
			<p class="flex items-center gap-1.5 text-body-sm text-destructive">
				<CircleAlert class="size-icon-sm" />
				The server does not answer {API_QUANTIZE.FORMATS}: {formatsError}. Build the model server
				with the quantize route to use this page.
			</p>
		{:else}
			<div class="grid gap-1">
				<Label class="text-muted-foreground" for="quantize-format">Format</Label>

				<Select.Root bind:value={selectedFormat} type="single">
					<Select.Trigger class="w-full" id="quantize-format">
						{#if selectedFormatInfo}
							{selectedFormatInfo.name} - {selectedFormatInfo.bpw.toFixed(2)} bpw
						{:else}
							Pick a format
						{/if}
					</Select.Trigger>

					<Select.Content>
						{#each formats as format (format.id)}
							<Select.Item label={format.name} value={format.name}>
								<span class="flex w-full items-baseline justify-between gap-3">
									<span class="font-mono">{format.name}</span>
									<span class="text-caption tabular-nums text-muted-foreground">
										{format.bpw.toFixed(2)} bpw
									</span>
								</span>
							</Select.Item>
						{/each}
					</Select.Content>
				</Select.Root>

				<p class="text-caption text-muted-foreground">
					{formats.length} formats on this engine's ladder; the claimed bits per weight are the
					wire cost the output pays.
				</p>
			</div>
		{/if}
	</section>

	<section class="flex flex-col gap-3">
		<h2 class="text-label">Output</h2>

		<div class="grid gap-1">
			<Label class="text-muted-foreground" for="quantize-output">Output path (optional)</Label>

			<Input
				bind:value={output}
				class="font-mono"
				id="quantize-output"
				placeholder="Beside the input, as <input>-<format>.quant"
				type="text"
			/>
		</div>

		<Button class="self-start" disabled={!canSubmit} size="lg" type="submit" variant="default">
			{#if running}
				<Loader2 class="size-icon-md animate-spin" />
				Quantizing...
			{:else}
				<Wand2 class="size-icon-md" />
				Quantize
			{/if}
		</Button>
	</section>

	{#if result}
		<section class="rounded-xl border bg-muted/25 p-4" aria-live="polite">
			<h2 class="mb-2 flex items-center gap-1.5 text-label">
				<FileOutput class="size-icon-sm" />
				Written
			</h2>

			<dl class="grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-body-sm">
				<dt class="text-muted-foreground">File</dt>
				<dd class="truncate font-mono">{result.output}</dd>
				<dt class="text-muted-foreground">Format</dt>
				<dd>
					{result.format} ({result.bpw.toFixed(2)} bpw)
				</dd>
				<dt class="text-muted-foreground">Size</dt>
				<dd>{formatFileSize(result.output_bytes)}</dd>
				<dt class="text-muted-foreground">Tensors</dt>
				<dd class="tabular-nums">{result.tensors.toLocaleString()}</dd>
				<dt class="text-muted-foreground">Blocks</dt>
				<dd class="tabular-nums">{result.blocks.toLocaleString()}</dd>
				<dt class="text-muted-foreground">Weights</dt>
				<dd class="tabular-nums">{result.weights.toLocaleString()}</dd>
			</dl>
		</section>
	{/if}
</form>
