# Builtin Votes

Exposes the L4D2 voting interface to SourcePawn through `#include <builtinvotes>`. Declare `builtinvotes` in consumer metadata. The companion `builtinvotes_stocks.inc` is included automatically.

SourceMod loads this extension on demand. Keep the stock `core.phrases.txt` translation file in the base installation. Test a vote and its completion callback on a development server.

## Build

Run `make deps-extensions` followed by `make build-extensions` from the repository root. The L4D2 build uses the shared and L4D2 vote styles. The L4D1 and TF2 implementation units are excluded.

## Credits and source code

- **Author** · Ross Bemrose (Powerlord), A1mDev and the L4D-Community contributors.
- **Source code** · [L4D-Community/builtinvotes at 805e8e11](https://github.com/L4D-Community/builtinvotes/tree/805e8e11baa5520a439ebefb5a925ead267ca123)
- **Integration** · The [SirPlease import](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/25e8f0411eb0deb0ef0c3c0cfb6b76aa0b3c1627) identifies build 805e8e1. The public includes come from the [competitive distribution](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/include).

## Licenses and notices

The upstream [GPLv3 text](LICENSE) accompanies the extension. The original headers retain the AlliedModders exception and the authors’ notices. See the [SourceMod terms and exceptions](licenses/sourcemod/LICENSE.txt) for the SDK files. The build retains the original source headers.

[Metadata](metadata.json)
