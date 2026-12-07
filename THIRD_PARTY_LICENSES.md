# Third-Party Open-Source Licenses & Notices

`jiyi` distributes prebuilt binaries that include or statically/dynamically link the following open-source software components. We gratefully acknowledge their authors and contributors.

## Bundled Runtime Components

| Component | License | Upstream Repository |
|---|---|---|
| **llama.cpp / ggml** | MIT License | https://github.com/ggml-org/llama.cpp |
| **transcribe.cpp** | MIT License | https://github.com/handy-computer/transcribe.cpp |
| **simple** (SQLite FTS5 Chinese/Pinyin tokenizer) | MIT License | https://github.com/wangfenjin/simple |
| **cppjieba** | MIT License | https://github.com/yanyiwu/cppjieba |
| **SQLite** | Public Domain | https://www.sqlite.org/copyright.html |
| **sqlite-vec** | MIT / Apache-2.0 | https://github.com/asg017/sqlite-vec |
| **tree-sitter** & language grammars | MIT License | https://github.com/tree-sitter/tree-sitter |
| **Rust ecosystem crates** (`tokio`, `axum`, `reqwest`, `rusqlite`, `clap`, `serde`, `ring`, `tera`, `roaring`, `petgraph`, `sqids`, etc.) | MIT / Apache-2.0 / ISC / BSD | https://crates.io |

## On-Demand Open-Weight Models (Not Bundled)

`jiyi` release archives do **not** bundle third-party base model weights. When users invoke `jiyi models pull`, base GGUF files are downloaded directly from upstream Hugging Face repositories (or user-selected mirrors) under their respective licenses:

| Model | Upstream Source | License |
|---|---|---|
| **Qwen3.5-0.8B** (GGUF quantization via Unsloth) | `unsloth/Qwen3.5-0.8B-GGUF` (base: `Qwen/Qwen3.5-0.8B`) | Apache-2.0 |
| **EmbeddingGemma 2** (GGUF quantization via Unsloth) | `unsloth/embeddinggemma-2-GGUF` (base: Google Gemma) | Gemma Terms of Use |
| **Moonshine Base ZH** (GGUF quantization) | `handy-computer/moonshine-base-zh-gguf` | MIT License |

## MIT License Notice (llama.cpp, ggml, transcribe.cpp, simple, cppjieba, tree-sitter)

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
