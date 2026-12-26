# Sect

コンパイラが512バイト(1セクタ)に収まる小さな言語。

## 必要なもの

NASMと、DOSエミュレータ(Linuxはemu2、WindowsはMS-DOS Player)。

## ビルド

```
make
```

## 使い方(Linux)

```
emu2 sect.com < examples/hello.sect > hello.com
emu2 hello.com
```

## 使い方(Windows)

```
msdos sect.com < examples/hello.sect > hello.com
msdos hello.com
```

Windowsでは未確認。

## テスト

```
make test
```

## サイズ

`sect.com`は507バイト。

## 仕様

[docs/spec.md](docs/spec.md)

## 例

[examples/](examples/)
