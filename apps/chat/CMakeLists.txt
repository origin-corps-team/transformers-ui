set(TARGET transformers-ui)

set(TRANSFORMERS_UI_HF_BUCKET "origin-corps-team/transformers-ui" CACHE STRING "Hugging Face bucket name for prebuilt UI assets")
set(TRANSFORMERS_UI_GZIP      ON                  CACHE BOOL   "Apply gzip compress to assets to save bandwidth")
set(TRANSFORMERS_UI_HUGGING_FACE OFF              CACHE BOOL   "Include sharing conversations to Hugging Face, and its sign-in, in a UI built from source (the prebuilt UI has them)")

# Backward compat: forward old var to new one
if(DEFINED TRANSFORMERS_BUILD_WEBUI)
    set(TRANSFORMERS_BUILD_UI ${TRANSFORMERS_BUILD_WEBUI})
    message(DEPRECATION "TRANSFORMERS_BUILD_WEBUI is deprecated, use TRANSFORMERS_BUILD_UI instead")
endif()
if(DEFINED TRANSFORMERS_USE_PREBUILT_WEBUI)
    set(TRANSFORMERS_USE_PREBUILT_UI ${TRANSFORMERS_USE_PREBUILT_WEBUI})
    message(DEPRECATION "TRANSFORMERS_USE_PREBUILT_WEBUI is deprecated, use TRANSFORMERS_USE_PREBUILT_UI instead")
endif()
if(DEFINED TRANSFORMERS_WEBUI_HF_BUCKET)
    set(TRANSFORMERS_UI_HF_BUCKET ${TRANSFORMERS_WEBUI_HF_BUCKET})
    message(DEPRECATION "TRANSFORMERS_WEBUI_HF_BUCKET is deprecated, use TRANSFORMERS_UI_HF_BUCKET instead")
endif()

# Resolve HF asset version: explicit env var > derived from build number > unset
if(DEFINED ENV{HF_WEBUI_VERSION})
    set(HF_UI_VERSION "$ENV{HF_WEBUI_VERSION}")
    message(DEPRECATION "HF_WEBUI_VERSION env var is deprecated, use HF_UI_VERSION instead")
elseif(DEFINED ENV{HF_UI_VERSION})
    set(HF_UI_VERSION "$ENV{HF_UI_VERSION}")
elseif(DEFINED TRANSFORMERS_BUILD_NUMBER)
    set(HF_UI_VERSION "b${TRANSFORMERS_BUILD_NUMBER}")
    # a shallow clone has no history, so the build number from git is wrong:
    # use the release tag on HEAD if it was fetched, else 'latest'
    if(Git_FOUND AND "${TRANSFORMERS_BUILD_NUMBER}" STREQUAL "${BUILD_NUMBER}")
        execute_process(
            COMMAND ${GIT_EXECUTABLE} rev-parse --is-shallow-repository
            WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
            OUTPUT_VARIABLE UI_GIT_SHALLOW
            OUTPUT_STRIP_TRAILING_WHITESPACE
            ERROR_QUIET
        )
        if(UI_GIT_SHALLOW STREQUAL "true")
            set(HF_UI_VERSION "latest")
            execute_process(
                COMMAND ${GIT_EXECUTABLE} describe --tags --exact-match --match "b[0-9]*" HEAD
                WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
                OUTPUT_VARIABLE UI_GIT_TAG
                OUTPUT_STRIP_TRAILING_WHITESPACE
                RESULT_VARIABLE UI_GIT_TAG_RES
                ERROR_QUIET
            )
            if(UI_GIT_TAG_RES EQUAL 0 AND UI_GIT_TAG MATCHES "^b[0-9]+$")
                set(HF_UI_VERSION "${UI_GIT_TAG}")
            endif()
            message(STATUS "UI: shallow clone, prebuilt UI version: ${HF_UI_VERSION}")
        endif()
    endif()
else()
    set(HF_UI_VERSION "")
endif()

if(NOT "${HF_UI_VERSION}" STREQUAL "" AND NOT HF_UI_VERSION MATCHES "^[A-Za-z0-9._-]+$")
    message(FATAL_ERROR "UI: invalid HF_UI_VERSION='${HF_UI_VERSION}' - must match ^[A-Za-z0-9._-]+$")
endif()

set(UI_CPP "${CMAKE_CURRENT_BINARY_DIR}/ui.cpp")
set(UI_H   "${CMAKE_CURRENT_BINARY_DIR}/ui.h")

# Provision assets and generate ui.cpp/ui.h natively in CMake at build time.
# The generated sources are compiled by the regular target toolchain; no
# build-time host executable is needed (works in any cross-compile setup).
# The script uses copy_if_different semantics, so the library below only
# recompiles when the generated contents actually change.
add_custom_target(transformers-ui-assets ALL
    BYPRODUCTS ${UI_CPP} ${UI_H}
    COMMAND ${CMAKE_COMMAND}
        "-DUI_SOURCE_DIR=${CMAKE_CURRENT_SOURCE_DIR}"
        "-DUI_BINARY_DIR=${CMAKE_CURRENT_BINARY_DIR}"
        "-DTRANSFORMERS_SOURCE_DIR=${PROJECT_SOURCE_DIR}"
        "-DTRANSFORMERS_BUILD_NUMBER=${TRANSFORMERS_BUILD_NUMBER}"
        "-DHF_BUCKET=${TRANSFORMERS_UI_HF_BUCKET}"
        "-DHF_VERSION=${HF_UI_VERSION}"
        "-DHF_ENABLED=${TRANSFORMERS_USE_PREBUILT_UI}"
        "-DBUILD_UI=${TRANSFORMERS_BUILD_UI}"
        "-DTRANSFORMERS_UI_GZIP=${TRANSFORMERS_UI_GZIP}"
        "-DTRANSFORMERS_UI_HUGGING_FACE=${TRANSFORMERS_UI_HUGGING_FACE}"
        -P "${PROJECT_SOURCE_DIR}/scripts/ui-assets.cmake"
    COMMENT "Provisioning UI assets"
    VERBATIM
)

set_source_files_properties(${UI_CPP} ${UI_H} PROPERTIES GENERATED TRUE)

add_library(${TARGET} STATIC ${UI_CPP} ${UI_H})
target_compile_features(${TARGET} PRIVATE cxx_std_17)
add_dependencies(${TARGET} transformers-ui-assets)

if (BUILD_SHARED_LIBS)
    set_target_properties(${TARGET} PROPERTIES POSITION_INDEPENDENT_CODE ON)
endif()

target_include_directories(${TARGET} PUBLIC
    ${CMAKE_CURRENT_BINARY_DIR}
)
