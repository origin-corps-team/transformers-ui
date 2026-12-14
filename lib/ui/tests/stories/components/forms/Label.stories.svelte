<script lang="ts" module>
	import { Input } from '@origin-corps-team/transformers-ui/ui/input';
	import { Label } from '@origin-corps-team/transformers-ui/ui/label';
	import { defineMeta } from '@storybook/addon-svelte-csf';

	const { Story } = defineMeta({
		component: Label,
		parameters: {
			layout: 'centered'
		},
		title: 'Transformers UI/Components/Forms/Label'
	});
</script>

<Story asChild name="Default">
	<div class="grid w-72 gap-2">
		<Label for="story-api-key">API key</Label>

		<Input id="story-api-key" placeholder="sk-..." />
	</div>
</Story>
