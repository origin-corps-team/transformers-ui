# Inputs used to decide whether the npm build output is up-to-date.

set(UI_SOURCE_GLOBS
    src/*
    static/*
    # Transformers UI and the harness, which the app compiles from source
    ../../lib/ui/src/lib/*
    # Transformers Voice, also compiled from source
    ../../lib/voice/src/*
    ../../lib/harness/src/*
    # and Transformers Hugging Face
    ../../lib/huggingface/src/*
)

set(UI_SOURCE_FILES
    package.json
    package-lock.json
    src/.gitignore
    vite.config.ts
    tsconfig.json
    scripts/transformers-ui.js
    scripts/vite-plugin-transformers-ui.ts
    ../../lib/ui/package.json
    scripts/vite-plugin-transformers-cpp-build.ts
)
