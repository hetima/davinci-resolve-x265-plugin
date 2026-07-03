# davinci-resolve-x265-plugin

DaVinci Resolve Studio 用の x265 IOPlugin です。
## Build

初回は submodule を取得してください。

```powershell
git submodule update --init --recursive
```

ビルドは PowerShell スクリプトから実行します。

```powershell
.\scripts\build.ps1
```

このスクリプトは以下を順番に実行します。

1. `third_party/x265` から 8bit x265 static library をビルド
2. `third_party/x265` から 10bit x265 static library をビルド
3. `x265_encoder.dvcp` と `x265_encoder_10b.dvcp` をビルド

成果物は次の場所に出力されます。

```text
build/plugin/bin/Release/
```

## References

このリポジトリの初期実装は、以下のリポジトリを参照しています。

- [gdaswani/x265_encoder](https://github.com/gdaswani/x265_encoder)
- [gdaswani/x265_encoder_10b](https://github.com/gdaswani/x265_encoder_10b)

上記 2 つのリポジトリは、Blackmagic Design の `x264_encoder_plugin` sample をベースにした DaVinci Resolve Studio 用 x265 IOPlugin 実装です。

## License

このリポジトリは GPL-2.0 ライセンスです。詳細は [LICENSE](LICENSE) を参照してください。

x265 は GPL-2.0 ライセンスです。詳細は `third_party/x265/COPYING` を参照してください。
