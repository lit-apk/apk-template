#!/usr/bin/env -S nim --hints:off

import std/[os, sequtils, strutils]

proc pkg2cls(pkg: string): string =
  pkg.split('_').map(capitalizeAscii).join()
let argIdx = paramCount()  # paramStr(1) is --hints:off
#assert paramStr(startIdx) == "e"
let purePkg = paramStr(argIdx)
if '.' in purePkg:
  quit "currently only support rename the last part of pkg name, no '.' allowed in arg"
let pkg = purePkg.replace('-', '_')
let cls = pkg.pkg2cls

rmFile ".github/workflows/template-only.yml"

const oldPkg = "example"
const oldCls = oldPkg.pkg2cls

proc subs(fn: string, pairs: varargs[(string, string)]) =
  writeFile fn, readFile(fn).multiReplace pairs

var toRenU = [
  "app/src/main/res/values/strings.xml",
  "app/src/main/res/values/themes.xml",
  "app/src/main/AndroidManifest.xml",
]
var toRenL = [
  "settings.gradle.kts",
  "app/build.gradle.kts",
  "app/src/test/java/top/lighilit/example/ExampleUnitTest.kt",
  "app/src/androidTest/java/top/lighilit/example/ExampleInstrumentedTest.kt",
  "app/src/main/java/top/lighilit/example/ui/theme/Color.kt",
  "app/src/main/java/top/lighilit/example/ui/theme/Type.kt",
]
var toRenLU = [
  "app/src/main/java/top/lighilit/example/ui/theme/Theme.kt",
  "app/src/main/java/top/lighilit/example/MainActivity.kt",
]


for f in toRenU:
  subs f, (oldCls, cls)
for f in toRenL:
  subs f, (oldPkg, pkg)
for f in toRenLU:
  subs f, (oldPkg, pkg), (oldCls, cls)


for i in ["main", "androidTest", "test"]:
  withDir "app/src/$#/java/top/lighilit/".format(i):
    mvDir oldPkg, pkg

