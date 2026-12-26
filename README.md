# Sect

コンパイラが1セクタ(512バイト)に収まる、小さなプログラミング言語です。`sect.com`は507バイトです。

ドキュメント: https://rimsky-yamatov.github.io/sect/

## 特徴

- 16bitの整数、変数`a`〜`z`
- if / else、while、関数(再帰呼び出し可)
- 1文字の入出力とメモリの読み書き
- DOSの`.COM`を直接出力(アセンブラやリンカは不要)

## 使い方

NASMと、DOSエミュレータの[emu2](https://github.com/dmsc/emu2)が必要です。

```sh
git clone https://github.com/rimsky-yamatov/sect.git
cd sect
make
emu2 sect.com < examples/hello.sect > hello.com
emu2 hello.com        # Hello
```

Windowsでは[MS-DOS Player](http://takeda-toshiya.my.coocan.jp/msdos/)が使える想定ですが、未確認です。

## コードの例

1から20の2乗を表示します([examples/squares.sect](examples/squares.sect))。

```
(P 10000=d
  [d>1=t d>n&t : d/10=d]
  [d : n/d%10+'0. d/10=d])
1=i [i<21: i*i=n P 32. i+1=i]
```

## テスト

```sh
make test
```

## 構成

| 場所 | 内容 |
|---|---|
| `src/sect.asm` | コンパイラ本体 |
| `examples/` | プログラム例 |
| `tests/` | テスト |
| `docs/` | GitHub Pagesのサイト |

## 制限

- エラー検査はありません。
- 文字列リテラルはありません。
- 演算子と右辺の間に置けるのは空白だけです。

## ライセンス

[MIT](LICENSE)
