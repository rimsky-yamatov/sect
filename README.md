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
