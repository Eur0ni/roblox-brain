// Makes a .glb fit for a Roblox prop: merges duplicate materials, joins every piece that shares a
// material into one mesh, simplifies the shapes and drops material extensions Roblox ignores.
// Roblox's 3D importer only keeps colour that comes from textures, so:
//   * texture offset / rotation / tiling (KHR_texture_transform) is baked into the UVs;
//   * every piece gets a name that says how to colour it in Studio (one material per piece):
//     "C_<hex>" plain colour, "T<n>" textured, "Glass_<hex>_<alpha%>" see-through, plus "_glow"
//     for glowing (emissive) materials. Hex colours are sRGB, ready for Color3.fromHex.
// Setup once (needs Node.js): `npm install` in this folder.
// Usage: node slim.mjs <in.glb> <out.glb> [ratio, default 0.12] [error, default 0.0015]
// Vesna (assets/models/FortuneTeller.glb) was made with ratio 0.1, error 0.005.
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dedup, flatten, join, weld, simplify, prune } from '@gltf-transform/functions';
import { MeshoptSimplifier } from 'meshoptimizer';

const [input, output, ratioArg, errorArg] = process.argv.slice(2);
const ratio = Number(ratioArg || 0.12);
const error = Number(errorArg || 0.0015);

const io = new NodeIO().registerExtensions(ALL_EXTENSIONS);
const doc = await io.read(input);
const root = doc.getRoot();

// Bake texture transforms into each primitive's UVs (on a copy of the UV accessor).
const transformed = new Set();
for (const mesh of root.listMeshes()) {
	for (const prim of mesh.listPrimitives()) {
		const info = prim.getMaterial()?.getBaseColorTextureInfo();
		const tt = info?.getExtension('KHR_texture_transform');
		if (!tt) continue;
		const set = tt.getTexCoord() ?? info.getTexCoord();
		const uv = prim.getAttribute(`TEXCOORD_${set}`);
		if (!uv) continue;
		const [ox, oy] = tt.getOffset();
		const [sx, sy] = tt.getScale();
		const r = tt.getRotation();
		const c = Math.cos(r);
		const s = Math.sin(r);
		const copy = uv.clone();
		const el = [0, 0];
		for (let i = 0; i < copy.getCount(); i++) {
			copy.getElement(i, el);
			const [u, v] = el;
			copy.setElement(i, [c * sx * u + s * sy * v + ox, -s * sx * u + c * sy * v + oy]);
		}
		prim.setAttribute(`TEXCOORD_${set}`, copy);
		transformed.add(info);
	}
}
for (const info of transformed) {
	info.setExtension('KHR_texture_transform', null);
}

// Drop the shiny material extensions (clearcoat, iridescence, transmission...).
for (const m of root.listMaterials()) {
	for (const ext of m.listExtensions()) {
		m.setExtension(ext.extensionName, null);
	}
}
for (const ext of root.listExtensionsUsed()) {
	if (ext.extensionName.startsWith('KHR_materials_') || ext.extensionName === 'KHR_texture_transform') ext.dispose();
}

await MeshoptSimplifier.ready;
await doc.transform(
	dedup(),
	flatten(),
	join({ keepNamed: false }),
	weld(),
	simplify({ simplifier: MeshoptSimplifier, ratio, error, lockBorder: false }),
	prune(),
);

// One primitive per node, so every Roblox part has exactly one material.
const scene = root.listScenes()[0];
for (const node of [...root.listNodes()]) {
	const mesh = node.getMesh();
	if (!mesh || mesh.listPrimitives().length < 2) continue;
	for (const prim of mesh.listPrimitives().slice(1)) {
		mesh.removePrimitive(prim);
		const extra = doc.createNode().setMesh(doc.createMesh().addPrimitive(prim)).setMatrix(node.getMatrix());
		const parent = node.getParentNode();
		if (parent) parent.addChild(extra);
		else scene.addChild(extra);
	}
}

const toSrgb = (c) => {
	const v = c <= 0.0031308 ? c * 12.92 : 1.055 * Math.pow(c, 1 / 2.4) - 0.055;
	return Math.round(Math.min(1, Math.max(0, v)) * 255).toString(16).padStart(2, '0');
};

// Name each piece after how Studio must colour it.
const used = new Map();
let textured = 0;
let pieces = 0;
let tris = 0;
for (const node of root.listNodes()) {
	const mesh = node.getMesh();
	if (!mesh) continue;
	const prim = mesh.listPrimitives()[0];
	const mat = prim.getMaterial();
	const [r, g, b, a] = mat ? mat.getBaseColorFactor() : [1, 1, 1, 1];
	const hex = toSrgb(r) + toSrgb(g) + toSrgb(b);
	const glow = mat && mat.getEmissiveFactor().some((c) => c > 0.05) ? '_glow' : '';
	let name;
	if (mat && (mat.getAlphaMode() === 'BLEND' || a < 0.95)) name = `Glass_${hex}_${Math.round(a * 100)}`;
	else if (mat && mat.getBaseColorTexture()) name = `T${textured++}`;
	else name = `C_${hex}`;
	name += glow;
	const n = (used.get(name) || 0) + 1;
	used.set(name, n);
	if (n > 1) name += `_${n}`;
	node.setName(name);
	mesh.setName(name);
	pieces++;
	const idx = prim.getIndices();
	tris += (idx ? idx.getCount() : prim.getAttribute('POSITION').getCount()) / 3;
}

await io.write(output, doc);
console.log(`out: ${pieces} pieces, ${Math.round(tris)} triangles, ${transformed.size} texture transforms baked`);
