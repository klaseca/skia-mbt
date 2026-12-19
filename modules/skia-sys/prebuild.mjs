#!/usr/bin/env node

import fs from 'node:fs'
import path from 'node:path'
import { projectSdk, runtimePaths, windowsRuntime } from './project-sdk.mjs'
import skia from './src/skia_revision_gen.json' with { type: 'json' }

const packageName = 'klaseca/skia-sys'
const setupCommand = 'moonx klaseca/skia-setup/cmd'

const platforms = {
  windows: { name: 'windows', library: 'libSkiaSharp.lib' },
  linux: { name: 'linux', library: 'libSkiaSharp.so' },
  macos: { name: 'macos', library: 'libSkiaSharp.dylib' },
}

const architectures = {
  x86_64: 'x64',
  aarch64: 'arm64',
  x86: 'x86',
  arm: 'arm',
}

const toFlagPath = (file) => {
  const normalized = file
    .replace(/^\\\\\?\\UNC\\/i, '\\\\')
    .replace(/^\\\\\?\\/, '')
    .replaceAll(path.sep, '/')
  return /\s/.test(normalized) ? `"${normalized.replaceAll('"', '\\"')}"` : normalized
}

function fail(message) {
  console.error(`Skia prebuild: ${message}`)
  process.exit(1)
}

const hostOs = process.env.MOON_HOST_OS
const hostArch = process.env.MOON_HOST_ARCH

if (!hostOs || !hostArch) {
  fail('MOON_HOST_OS and MOON_HOST_ARCH are required; run the prebuild script through moon')
}

const platform = platforms[hostOs]
const architecture = architectures[hostArch]

if (!platform || !architecture) {
  fail(`unsupported host ${hostOs}/${hostArch}`)
}

const installed = process.env.SKIA_PATH ? null : projectSdk('skia', skia.revision, setupCommand)
const configuredSkiaPath = process.env.SKIA_PATH || installed

if (!configuredSkiaPath) {
  fail(`run ${setupCommand} from the project or set SKIA_PATH to an existing SDK`)
}

if (!path.isAbsolute(configuredSkiaPath)) {
  fail('SKIA_PATH must be an absolute path')
}

const skiaPath = path.resolve(configuredSkiaPath)

const defaultOutDir = path.join(
  skiaPath,
  'out',
  platform.name,
  architecture,
  'release',
)

const libFile = path.join(defaultOutDir, platform.library)

if (!fs.existsSync(path.join(skiaPath, 'include', 'c', 'sk_types.h'))) {
  const fix = installed ? `Run ${setupCommand} --reinstall with the original setup options` : 'Set SKIA_PATH to the root containing include/c'
  fail(
    `missing Skia C headers at ${skiaPath}. ${fix}`,
  )
}

if (!fs.existsSync(libFile)) {
  const fix = installed ? `Run ${setupCommand} --reinstall with the original setup options` : 'Build or provide the dependency selected by SKIA_PATH'
  fail(
    `missing Skia library at ${libFile}. ${fix}`,
  )
}

let compileFlags = `-I${toFlagPath(skiaPath)} -DSKIA_C_DLL`
let linkConfig = { package: packageName, link_flags: toFlagPath(libFile) }
if (hostOs !== 'windows') {
  // Link by name so an adjacent library can satisfy the runtime dependency,
  // including builds of libSkiaSharp that do not declare a SONAME.
  linkConfig = {
    package: packageName,
    link_libs: ['SkiaSharp'],
    link_search_paths: [defaultOutDir],
    link_flags: runtimePaths([defaultOutDir]),
  }
} else if (installed) {
  const runtime = windowsRuntime('skia', 'libSkiaSharp.dll', [defaultOutDir], setupCommand)
  compileFlags += runtime.compileFlags
  linkConfig.link_flags += ' ' + runtime.linkFlags
}

process.stdout.write(
  JSON.stringify({
    vars: {
      SKIA_STUB_CC_FLAGS: compileFlags,
    },
    link_configs: [linkConfig],
  }),
)
