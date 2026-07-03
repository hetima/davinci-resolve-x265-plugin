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
