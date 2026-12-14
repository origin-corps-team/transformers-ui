<script lang="ts" module>
	import { defineMeta } from '@storybook/addon-svelte-csf';
	import ModelsManagerModelsTable from '#lib/components/app/models/ModelsManager/ModelsManagerModelsTable.svelte';
	import type {
		ModelQuantGroup,
		ModelsTableGroup
	} from '#lib/components/app/models/ModelsManager/utils.ts';
	import { MODELS_TABLE_GROUP_LABELS } from '#lib/constants/index.ts';
	import { ModelGroupKind, ModelsTableGroupKind, ServerModelStatus } from '#lib/enums/index.ts';
	import { modelsStore } from '#lib/stores/models/index.svelte.ts';
	import type { ModelOption } from '#lib/types/models.js';

	const { Story } = defineMeta({
		parameters: {
			layout: 'fullscreen'
		},
		title: 'Transformers Chat/Models/ModelsManager'
	});

	const option = (model: string, name: string, contextLength?: number): ModelOption => ({
		capabilities: [],
		contextLength,
		id: model,
		model,
		name
	});

	const repo = (base: ModelOption, quants: ModelOption[]): ModelQuantGroup => ({
		base,
		key: base.model.split(':')[0],
		kind: ModelGroupKind.QUANTS,
		quants
	});

	const qwen = option('origin-corps-team/Qwen3.8-27B-GGUF:Q4_K_M', 'Qwen3.8-27B', 131_072);
	const qwenQ8 = option('origin-corps-team/Qwen3.8-27B-GGUF:Q8_0', 'Qwen3.8-27B', 131_072);
	const transformers = option('unsloth/Transformers-3.2-3B-GGUF:Q4_K_M', 'Transformers-3.2-3B', 8192);
	const hiddenRepo = option('org/Experimental-MoE-GGUF:Q4_K_M', 'Experimental-MoE', 32_768);

	const section = (
		kind: ModelsTableGroupKind,
		items: ModelQuantGroup[],
		key = kind
	): ModelsTableGroup => ({
		items,
		key,
		kind,
		label: MODELS_TABLE_GROUP_LABELS[kind]
	});

	// the rows read the store for favorites, hidden ids and the load status
	modelsStore.models = [qwen, qwenQ8, transformers, hiddenRepo];
	modelsStore.favoriteModelIds = new Set([transformers.model]);
	modelsStore.hiddenModelIds = new Set([hiddenRepo.id]);
	modelsStore.routerModels = [
		{
			created: 0,
			id: qwen.model,
			in_cache: true,
			object: 'model',
			owned_by: 'transformers',
			path: `/models/${qwen.model}`,
			status: { value: ServerModelStatus.LOADED }
		}
	];
</script>

<script lang="ts">
	let selectedId = $state<string | null>(null);

	const isFavorite = (picked: ModelOption) => modelsStore.favoriteModelIds.has(picked.model);
</script>

<Story name="Default">
	<div class="h-[36rem] bg-background p-4">
		<ModelsManagerModelsTable
			groups={[
				section(ModelsTableGroupKind.LOADED, [repo(qwen, [qwen])]),
				section(ModelsTableGroupKind.FAVORITES, [repo(transformers, [transformers])]),
				section(ModelsTableGroupKind.LOCAL, [repo(qwen, [qwen, qwenQ8])]),
				section(ModelsTableGroupKind.HIDDEN, [repo(hiddenRepo, [hiddenRepo])])
			]}
			{isFavorite}
			onSelect={(picked: ModelOption) => (selectedId = picked.id)}
			{selectedId}
		/>
	</div>
</Story>
