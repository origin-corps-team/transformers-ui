<!--
	What this Storybook holds, as building blocks: the Transformers Brand at the base, Transformers UI built on it, Transformers Chat built
	from Transformers UI, and the communications made from the brand and the app beside them. Transformers Chat, the one people use,
	carries the cinder mark; the brand carries the icon, typed as Transformers Sans's lockup glyph. Beside Transformers Chat, a
	dashed, dimmed slot for the other apps anyone can build on Transformers UI.
-->
<div class="stack">
	<div class="block chat card-surface rounded-xl">
		<span class="n">03</span>

		<h3>Transformers Chat</h3>

		<p>The app, built from Transformers UI</p>
	</div>

	<div class="block apps rounded-xl">
		<h3>Other apps</h3>

		<p>Yours, built on Transformers UI</p>
	</div>

	<div class="block comms card-surface rounded-xl">
		<h3>Communications</h3>

		<p>Posts, store screenshots, link previews and swag, made from the brand and the app</p>
	</div>

	<div class="block ui card-surface rounded-xl">
		<span class="n">02</span>

		<h3>Transformers UI</h3>

		<p>The components and their tokens</p>
	</div>

	<div class="block brand card-surface rounded-xl">
		<span class="n">01</span>

		<!-- the lockup glyph, U+E002: Transformers Sans's capital icon with the gap before the name built in -->
		<h3>&#xE002;Transformers Brand</h3>

		<p>The icon, Transformers Sans and Transformers Mono, the colours</p>
	</div>
</div>

<style>
	.stack {
		display: grid;
		grid-template-columns: minmax(0, 2fr) minmax(0, 1.4fr) minmax(0, 2fr);
		grid-template-areas:
			'chat apps comms'
			'ui ui comms'
			'brand brand brand';
		gap: 8px;
	}

	.block {
		display: grid;
		grid-template-columns: auto minmax(0, 1fr);
		gap: 4px 12px;
		align-content: center;
		align-items: baseline;
		padding: 16px 20px;
	}

	.chat {
		grid-area: chat;
	}

	.ui {
		grid-area: ui;
	}

	/* not one of ours: a slot, dashed and dimmed, for whatever someone builds next */
	.apps {
		grid-area: apps;
		grid-template-columns: minmax(0, 1fr);
		border: 1.5px dashed color-mix(in oklab, var(--fg-muted) 55%, transparent);
		opacity: 0.7;
	}

	.apps p {
		grid-column: 1;
	}

	.brand {
		grid-area: brand;
	}

	.comms {
		grid-area: comms;
		grid-template-columns: minmax(0, 1fr);
	}

	.n {
		color: var(--figure-muted);
		font: 500 12px var(--mono);
	}

	/* the one accent: the app people use */
	.chat .n {
		color: var(--art-cinder);
	}

	h3 {
		margin: 0;
		font-size: 18px;
		font-weight: 600;
	}

	p {
		grid-column: 2;
		margin: 0;
		color: var(--figure-muted);
		font-size: 15px;
		line-height: 1.45;
	}

	.comms p {
		grid-column: 1;
	}

	@media (max-width: 640px) {
		.stack {
			grid-template-columns: minmax(0, 1fr);
			grid-template-areas: 'chat' 'apps' 'ui' 'brand' 'comms';
		}
	}
</style>
