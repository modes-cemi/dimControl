# Clean, reconnect and optionally order boundary segments of a 3D mesh

Cleans boundary segments extracted from a `mesh3d` object by optionally
removing segments associated with specified vertices, removing redundant
connections, long segments and small connected groups, and reconnecting
disconnected boundary endpoints. The resulting segments can also be
ordered.

## Usage

``` r
cleanBoundarySegments(
  iBorder,
  baseMesh,
  excludeVert = NULL,
  minGroupSize = 10,
  order = FALSE
)
```

## Arguments

- iBorder:

  Integer 2 x n matrix containing the boundary segment indices, where
  each column defines a segment by the indices of its two vertices.

- baseMesh:

  `mesh3d` object containing the mesh geometry associated with the
  boundary segments.

- excludeVert:

  Integer vector or list of integer vectors containing vertex indices
  associated with segments to be excluded. Segments whose two endpoints
  belong to these vertices are removed. Defaults to `NULL`.

- minGroupSize:

  Integer. Minimum number of segments required for a connected group to
  be retained. Defaults to `10`.

- order:

  Logical. Whether to order the cleaned boundary segments according to
  their connectivity. Defaults to `FALSE`.

## Value

Integer 2 x n matrix containing the cleaned and reconnected boundary
segments, optionally ordered when `order = TRUE`.

## Details

Boundary segments are processed in several steps. If `excludeVert` is
provided, segments whose two endpoints belong to the specified vertices
are removed first. This can be used, for example, to exclude segments
associated with intersections between different mesh components.

Vertices incident to more than two boundary segments are then simplified
by retaining only two connections. Segments whose length exceeds the
98th percentile of segment lengths in the XY plane are removed, followed
by connected groups containing fewer than `minGroupSize` segments.

Finally, vertices incident to a single remaining boundary segment are
identified as disconnected endpoints. These endpoints are paired
according to their nearest neighbor in the XY plane using
[`FNN::get.knnx()`](https://rdrr.io/pkg/FNN/man/get.knn.html), and the
corresponding connecting segments are added to the boundary.

If `order = TRUE`, the resulting segments are ordered using
[`sortSegments()`](https://modes-cemi.github.io/dimControl/reference/sortSegments.md)
to form a continuous sequence based on their connectivity. This requires
the cleaned boundary to form a single connected chain or closed loop.

## See also

[`getBoundarySegments()`](https://modes-cemi.github.io/dimControl/reference/getBoundarySegments.md),
[`sortSegments()`](https://modes-cemi.github.io/dimControl/reference/sortSegments.md)

## Examples

``` r
# Create a rectangular mesh with a triangular hole
vertices <- matrix(
  c(
    0, 0, 0,
    4, 0, 0,
    4, 2, 0,
    0, 2, 0,
    1.5, 0.8, 0,
    2.2, 0.8, 0,
    1.8, 1.4, 0
  ),
  ncol = 3,
  byrow = TRUE
)

# Define the triangular faces around the hole
triangles <- matrix(
  c(
    1, 2, 5,
    2, 6, 5,
    2, 3, 6,
    3, 7, 6,
    3, 4, 7,
    4, 1, 7,
    1, 5, 7
  ),
  ncol = 3,
  byrow = TRUE
)

# Create the mesh
baseMesh <- tmesh3d(
  vertices = t(vertices),
  indices = t(triangles),
  homogeneous = FALSE
)

# Extract boundary segment indices
iBorder <- getBoundarySegments(baseMesh)

# Clean, reconnect and order the boundary segments
cleanBorder <- cleanBoundarySegments(
  iBorder, baseMesh, minGroupSize = 4, order = TRUE
)

# Represent the original mesh and boundaries
open3d()
mfrow3d(1, 3)

shade3d(baseMesh, color = "lightgray")
title3d("Mesh", line = 8, level = 2)

next3d()
shade3d(mesh3d(vertices = baseMesh$vb, segments = iBorder))
title3d("Original boundary", line = 8, level = 2)

next3d()
shade3d(mesh3d(vertices = baseMesh$vb, segments = cleanBorder))
title3d("Cleaned and ordered boundary", line = 8, level = 2)
3D plot

{"x":{"material":{"color":"#000000","alpha":1,"lit":true,"ambient":"#000000","specular":"#FFFFFF","emission":"#000000","shininess":50,"smooth":true,"front":"filled","back":"filled","size":3,"lwd":1,"fog":true,"point_antialias":false,"line_antialias":false,"texture":null,"textype":"rgb","texmode":"modulate","texmipmap":false,"texminfilter":"linear","texmagfilter":"linear","texenvmap":false,"depth_mask":true,"depth_test":"less","isTransparent":false,"polygon_offset":[0,0],"margin":"","floating":false,"tag":"","blend":["src_alpha","one_minus_src_alpha"]},"rootSubscene":25,"objects":{"35":{"id":35,"type":"triangles","material":{},"vertices":"0","colors":"2","centers":"3","normals":"1","ignoreExtent":false,"flags":32771},"37":{"id":37,"type":"text","material":{"lit":false,"margin":0,"edge":[0,1,1]},"vertices":"4","colors":"5","texts":[["Mesh"]],"cex":[[1]],"adj":[[0.5,0.5,0.5]],"centers":"6","family":[["sans"]],"font":[[1]],"ignoreExtent":true,"flags":33808},"38":{"id":38,"type":"lines","material":{"lit":false},"vertices":"7","colors":"8","centers":"9","ignoreExtent":false,"flags":32832},"40":{"id":40,"type":"text","material":{"lit":false,"margin":0,"edge":[0,1,1]},"vertices":"10","colors":"11","texts":[["Original boundary"]],"cex":[[1]],"adj":[[0.5,0.5,0.5]],"centers":"12","family":[["sans"]],"font":[[1]],"ignoreExtent":true,"flags":33808},"41":{"id":41,"type":"lines","material":{"lit":false},"vertices":"13","colors":"14","centers":"15","ignoreExtent":false,"flags":32832},"43":{"id":43,"type":"text","material":{"lit":false,"margin":0,"edge":[0,1,1]},"vertices":"16","colors":"17","texts":[["Cleaned and ordered boundary"]],"cex":[[1]],"adj":[[0.5,0.5,0.5]],"centers":"18","family":[["sans"]],"font":[[1]],"ignoreExtent":true,"flags":33808},"29":{"id":29,"type":"light","vertices":[[0,0,1]],"colors":[[1,1,1,1],[1,1,1,1],[1,1,1,1]],"viewpoint":true,"finite":false},"31":{"id":31,"type":"background","material":{"lit":false,"back":"lines"},"colors":"19","centers":"20","sphere":false,"fogtype":"none","fogscale":1,"flags":32768},"36":{"id":36,"type":"bboxdeco","material":{"front":"culled","back":"culled"},"colors":"21","axes":{"mode":["none","none","none"],"step":[-1,-1,-1],"nticks":[0,0,0],"marklen":[15,15,15],"expand":[1.029999971389771,1.029999971389771,1.029999971389771]},"draw_front":false,"flags":32769},"39":{"id":39,"type":"bboxdeco","material":{"front":"culled","back":"culled"},"colors":"22","axes":{"mode":["none","none","none"],"step":[-1,-1,-1],"nticks":[0,0,0],"marklen":[15,15,15],"expand":[1.029999971389771,1.029999971389771,1.029999971389771]},"draw_front":false,"flags":32769},"42":{"id":42,"type":"bboxdeco","material":{"front":"culled","back":"culled"},"colors":"23","axes":{"mode":["none","none","none"],"step":[-1,-1,-1],"nticks":[0,0,0],"marklen":[15,15,15],"expand":[1.029999971389771,1.029999971389771,1.029999971389771]},"draw_front":false,"flags":32769},"32":{"id":32,"type":"subscene","par3d":{"antialias":8,"FOV":30,"ignoreExtent":false,"listeners":32,"mouseMode":{"none":"none","left":"trackball","right":"zoom","middle":"fov","wheel":"pull"},"observer":[0,0,10.94336986541748],"modelMatrix":[[1,0,0,-2],[0,0.3420201539993286,0.9396926164627075,-0.3420201539993286],[0,-0.9396926164627075,0.3420201539993286,-10.00367736816406],[0,0,0,1]],"projMatrix":[[3.732050657272339,0,0,0],[0,1.239157438278198,0,0],[0,0,-3.86370325088501,-39.44958114624023],[0,0,-1,0]],"skipRedraw":false,"userMatrix":[[1,0,0,0],[0,0.3420201433256682,0.9396926207859085,0],[0,-0.9396926207859085,0.3420201433256682,0],[0,0,0,1]],"userProjection":[[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]],"scale":[1,1,1],"viewport":{"x":0,"y":0,"width":0.33203125,"height":1},"zoom":1,"bbox":[0,4,0,2,0,0],"windowRect":[190,213,446,469],"family":"sans","font":1,"cex":1,"useFreeType":false,"fontname":"TT Arial","maxClipPlanes":8,"glVersion":4.6,"activeSubscene":0},"embeddings":{"viewport":"replace","projection":"replace","model":"replace","mouse":"inherit"},"objects":[36,35,37,29],"parent":25,"subscenes":[],"flags":34067},"33":{"id":33,"type":"subscene","par3d":{"antialias":8,"FOV":30,"ignoreExtent":false,"listeners":33,"mouseMode":{"none":"none","left":"trackball","right":"zoom","middle":"fov","wheel":"pull"},"observer":[0,0,10.94336986541748],"modelMatrix":[[1,0,0,-2],[0,0.3420201539993286,0.9396926164627075,-0.3420201539993286],[0,-0.9396926164627075,0.3420201539993286,-10.00367736816406],[0,0,0,1]],"projMatrix":[[3.732050657272339,0,0,0],[0,1.239157438278198,0,0],[0,0,-3.86370325088501,-39.44958114624023],[0,0,-1,0]],"skipRedraw":false,"userMatrix":[[1,0,0,0],[0,0.3420201433256682,0.9396926207859085,0],[0,-0.9396926207859085,0.3420201433256682,0],[0,0,0,1]],"userProjection":[[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]],"scale":[1,1,1],"viewport":{"x":0.33203125,"y":0,"width":0.33203125,"height":1},"zoom":1,"bbox":[0,4,0,2,0,0],"windowRect":[190,213,446,469],"family":"sans","font":1,"cex":1,"useFreeType":false,"fontname":"TT Arial","maxClipPlanes":8,"glVersion":4.6,"activeSubscene":0},"embeddings":{"viewport":"replace","projection":"replace","model":"replace","mouse":"inherit"},"objects":[39,38,40,29],"parent":25,"subscenes":[],"flags":34129},"34":{"id":34,"type":"subscene","par3d":{"antialias":8,"FOV":30,"ignoreExtent":false,"listeners":34,"mouseMode":{"none":"none","left":"trackball","right":"zoom","middle":"fov","wheel":"pull"},"observer":[0,0,10.94336986541748],"modelMatrix":[[1,0,0,-2],[0,0.3420201539993286,0.9396926164627075,-0.3420201539993286],[0,-0.9396926164627075,0.3420201539993286,-10.00367736816406],[0,0,0,1]],"projMatrix":[[3.732050657272339,0,0,0],[0,1.239157438278198,0,0],[0,0,-3.86370325088501,-39.44958114624023],[0,0,-1,0]],"skipRedraw":false,"userMatrix":[[1,0,0,0],[0,0.3420201433256682,0.9396926207859085,0],[0,-0.9396926207859085,0.3420201433256682,0],[0,0,0,1]],"userProjection":[[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]],"scale":[1,1,1],"viewport":{"x":0.6640625,"y":0,"width":0.33203125,"height":1},"zoom":1,"bbox":[0,4,0,2,0,0],"windowRect":[190,213,446,469],"family":"sans","font":1,"cex":1,"useFreeType":false,"fontname":"TT Arial","maxClipPlanes":8,"glVersion":4.6,"activeSubscene":0},"embeddings":{"viewport":"replace","projection":"replace","model":"replace","mouse":"inherit"},"objects":[42,41,43,29],"parent":25,"subscenes":[],"flags":34129},"25":{"id":25,"type":"subscene","par3d":{"antialias":8,"FOV":30,"ignoreExtent":false,"listeners":25,"mouseMode":{"none":"none","left":"trackball","right":"zoom","middle":"fov","wheel":"pull"},"observer":[0,0,823.132080078125],"modelMatrix":[[1,0,0,0],[0,0.3420201539993286,0.9396926164627075,0],[0,-0.9396926164627075,0.3420201539993286,-823.132080078125],[0,0,0,1]],"projMatrix":[[3.732050657272339,0,0,0],[0,3.732050657272339,0,0],[0,0,-3.863703727722168,-2967.29638671875],[0,0,-1,0]],"skipRedraw":false,"userMatrix":[[1,0,0,0],[0,0.3420201433256682,0.9396926207859085,0],[0,-0.9396926207859085,0.3420201433256682,0],[0,0,0,1]],"userProjection":[[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]],"scale":[1,1,1],"viewport":{"x":0,"y":0,"width":1,"height":1},"zoom":1,"bbox":[123,-123,123,-123,123,-123],"windowRect":[190,213,446,469],"family":"sans","font":1,"cex":1,"useFreeType":false,"fontname":"TT Arial","maxClipPlanes":8,"glVersion":4.6,"activeSubscene":0},"embeddings":{"viewport":"replace","projection":"replace","model":"replace","mouse":"replace"},"objects":[31,29,32,33,34],"subscenes":[32,33,34],"flags":34131}},"crosstalk":{"key":[],"group":[],"id":[],"options":[]},"width":576,"height":384,"buffer":{"accessors":[{"bufferView":0,"componentType":5126,"count":21,"type":"VEC3"},{"bufferView":1,"componentType":5126,"count":21,"type":"VEC3"},{"bufferView":2,"componentType":5126,"count":1,"type":"VEC4"},{"bufferView":3,"componentType":5126,"count":7,"type":"VEC3"},{"bufferView":4,"componentType":5126,"count":1,"type":"VEC3"},{"bufferView":5,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":6,"componentType":5126,"count":1,"type":"VEC3"},{"bufferView":7,"componentType":5126,"count":14,"type":"VEC3"},{"bufferView":8,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":9,"componentType":5126,"count":7,"type":"VEC3"},{"bufferView":10,"componentType":5126,"count":1,"type":"VEC3"},{"bufferView":11,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":12,"componentType":5126,"count":1,"type":"VEC3"},{"bufferView":13,"componentType":5121,"count":8,"type":"VEC3"},{"bufferView":14,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":15,"componentType":5121,"count":4,"type":"VEC3"},{"bufferView":16,"componentType":5126,"count":1,"type":"VEC3"},{"bufferView":17,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":18,"componentType":5126,"count":1,"type":"VEC3"},{"bufferView":19,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":20,"componentType":5121,"count":1,"type":"VEC3"},{"bufferView":21,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":22,"componentType":5121,"count":1,"type":"VEC4"},{"bufferView":23,"componentType":5121,"count":1,"type":"VEC4"}],"bufferViews":[{"buffer":0,"byteLength":252,"byteOffset":0},{"buffer":0,"byteLength":252,"byteOffset":252},{"buffer":0,"byteLength":16,"byteOffset":504},{"buffer":0,"byteLength":84,"byteOffset":520},{"buffer":0,"byteLength":12,"byteOffset":604},{"buffer":0,"byteLength":4,"byteOffset":616},{"buffer":0,"byteLength":12,"byteOffset":620},{"buffer":0,"byteLength":168,"byteOffset":632},{"buffer":0,"byteLength":4,"byteOffset":800},{"buffer":0,"byteLength":84,"byteOffset":804},{"buffer":0,"byteLength":12,"byteOffset":888},{"buffer":0,"byteLength":4,"byteOffset":900},{"buffer":0,"byteLength":12,"byteOffset":904},{"buffer":0,"byteLength":24,"byteOffset":916},{"buffer":0,"byteLength":4,"byteOffset":940},{"buffer":0,"byteLength":12,"byteOffset":944},{"buffer":0,"byteLength":12,"byteOffset":956},{"buffer":0,"byteLength":4,"byteOffset":968},{"buffer":0,"byteLength":12,"byteOffset":972},{"buffer":0,"byteLength":4,"byteOffset":984},{"buffer":0,"byteLength":3,"byteOffset":988},{"buffer":0,"byteLength":4,"byteOffset":991},{"buffer":0,"byteLength":4,"byteOffset":995},{"buffer":0,"byteLength":4,"byteOffset":999}],"buffers":[{"byteLength":1003,"bytes":"AAAAAAAAAAAAAAAAAACAQAAAAAAAAAAAAADAP83MTD8AAAAAAACAQAAAAAAAAAAAzcwMQM3M\nTD8AAAAAAADAP83MTD8AAAAAAACAQAAAAAAAAAAAAACAQAAAAEAAAAAAzcwMQM3MTD8AAAAA\nAACAQAAAAEAAAAAAZmbmPzMzsz8AAAAAzcwMQM3MTD8AAAAAAACAQAAAAEAAAAAAAAAAAAAA\nAEAAAAAAZmbmPzMzsz8AAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAZmbmPzMzsz8AAAAA\nAAAAAAAAAAAAAAAAAADAP83MTD8AAAAAZmbmPzMzsz8AAAAAAAAAAAAAAAAAAIA/AAAAAAAA\nAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAD//38/AAAAAAAAAAD//38/AAAAAAAAAAD//38/\nAAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAgAAAAAAAAIA/AAAAgAAA\nAAAAAIA/AAAAgAAAAAAAAIA/AAAAgAAAAAAAAIA/AAAAgAAAAAAAAIA/AAAAgAAAAAAAAIA/\nAAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAIAAAIA/AAAAAAAA\nAIAAAIA/AAAAAAAAAIAAAIA/1NNTP9TTUz/U01M/AACAP6uq6j+JiIg+AAAAAEREJECJiAg/\nAAAAAJqZWUDv7m4/AAAAAKuqKkA0M7M/AAAAAHh39z9nZuY/AAAAAJqZGT8SEZE/AAAAAM3M\njD+8uzs/AAAAAAAAwH8AAABBAAAAQAAAAAEAAMB/AAAAQQAAAEAAAAAAAAAAAAAAAAAAAIBA\nAAAAAAAAAAAAAIBAAAAAAAAAAAAAAIBAAAAAQAAAAAAAAIBAAAAAQAAAAAAAAAAAAAAAQAAA\nAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAADNzAxAzcxMPwAAAAAAAMA/zcxMPwAAAABmZuY/\nMzOzPwAAAADNzAxAzcxMPwAAAAAAAMA/zcxMPwAAAABmZuY/MzOzPwAAAAAAAAABAAAAQAAA\nAAAAAAAAAACAQAAAgD8AAAAAAAAAQAAAAEAAAAAAAAAAAAAAgD8AAAAAzczsP83MTD8AAAAA\nAAAAQM3MjD8AAAAAMzPTP83MjD8AAAAAAADAfwAAAEEAAABAAAAAAQAAwH8AAABBAAAAQAAA\nAAQAAAQAAAQCAAQCAAACAAACAAAAAAAAAAECAAAEAQACAgAAAQAAAMB/AAAAQQAAAEAAAAAB\nAADAfwAAAEEAAABAAQEBAQAAAAAAAAEAAAABAAAAAQ=="}]},"context":{"shiny":false,"rmarkdown":null},"vertexShader":"#line 2 1\n// File 1 is the vertex shader\n#ifdef GL_ES\n#ifdef GL_FRAGMENT_PRECISION_HIGH\nprecision highp float;\n#else\nprecision mediump float;\n#endif\n#endif\n\nattribute vec3 aPos;\nattribute vec4 aCol;\nuniform mat4 mvMatrix;\nuniform mat4 prMatrix;\nvarying vec4 vCol;\nvarying vec4 vPosition;\n\n#ifdef NEEDS_VNORMAL\nattribute vec3 aNorm;\nuniform mat4 normMatrix;\nvarying vec4 vNormal;\n#endif\n\n#if defined(HAS_TEXTURE) || defined (IS_TEXT)\nattribute vec2 aTexcoord;\nvarying vec2 vTexcoord;\n#endif\n\n#ifdef FIXED_SIZE\nuniform vec3 textScale;\n#endif\n\n#ifdef FIXED_QUADS\nattribute vec3 aOfs;\n#endif\n\n#ifdef IS_TWOSIDED\n#ifdef HAS_NORMALS\nvarying float normz;\nuniform mat4 invPrMatrix;\n#else\nattribute vec3 aPos1;\nattribute vec3 aPos2;\nvarying float normz;\n#endif\n#endif // IS_TWOSIDED\n\n#ifdef FAT_LINES\nattribute vec3 aNext;\nattribute vec2 aPoint;\nvarying vec2 vPoint;\nvarying float vLength;\nuniform float uAspect;\nuniform float uLwd;\n#endif\n\n#ifdef USE_ENVMAP\nvarying vec3 vReflection;\n#endif\n\nvoid main(void) {\n  \n#ifndef IS_BRUSH\n#if defined(NCLIPPLANES) || !defined(FIXED_QUADS) || defined(HAS_FOG) || defined(USE_ENVMAP)\n  vPosition = mvMatrix * vec4(aPos, 1.);\n#endif\n  \n#ifndef FIXED_QUADS\n  gl_Position = prMatrix * vPosition;\n#endif\n#endif // !IS_BRUSH\n  \n#ifdef IS_POINTS\n  gl_PointSize = POINTSIZE;\n#endif\n  \n  vCol = aCol;\n  \n// USE_ENVMAP implies NEEDS_VNORMAL\n\n#ifdef NEEDS_VNORMAL\n  vNormal = normMatrix * vec4(-aNorm, dot(aNorm, aPos));\n#endif\n\n#ifdef USE_ENVMAP\n  vReflection = normalize(reflect(vPosition.xyz/vPosition.w, \n                        normalize(vNormal.xyz/vNormal.w)));\n#endif\n  \n#ifdef IS_TWOSIDED\n#ifdef HAS_NORMALS\n  /* normz should be calculated *after* projection */\n  normz = (invPrMatrix*vNormal).z;\n#else\n  vec4 pos1 = prMatrix*(mvMatrix*vec4(aPos1, 1.));\n  pos1 = pos1/pos1.w - gl_Position/gl_Position.w;\n  vec4 pos2 = prMatrix*(mvMatrix*vec4(aPos2, 1.));\n  pos2 = pos2/pos2.w - gl_Position/gl_Position.w;\n  normz = pos1.x*pos2.y - pos1.y*pos2.x;\n#endif\n#endif // IS_TWOSIDED\n  \n#ifdef NEEDS_VNORMAL\n  vNormal = vec4(normalize(vNormal.xyz), 1);\n#endif\n  \n#if defined(HAS_TEXTURE) || defined(IS_TEXT)\n  vTexcoord = aTexcoord;\n#endif\n  \n#if defined(FIXED_SIZE) && !defined(ROTATING)\n  vec4 pos = prMatrix * mvMatrix * vec4(aPos, 1.);\n  pos = pos/pos.w;\n  gl_Position = pos + vec4(aOfs*textScale, 0.);\n#endif\n  \n#if defined(IS_SPRITES) && !defined(FIXED_SIZE)\n  vec4 pos = mvMatrix * vec4(aPos, 1.);\n  pos = pos/pos.w + vec4(aOfs,  0.);\n  gl_Position = prMatrix*pos;\n#endif\n  \n#ifdef FAT_LINES\n  /* This code was inspired by Matt Deslauriers' code in \n   https://mattdesl.svbtle.com/drawing-lines-is-hard */\n  vec2 aspectVec = vec2(uAspect, 1.0);\n  mat4 projViewModel = prMatrix * mvMatrix;\n  vec4 currentProjected = projViewModel * vec4(aPos, 1.0);\n  currentProjected = currentProjected/currentProjected.w;\n  vec4 nextProjected = projViewModel * vec4(aNext, 1.0);\n  vec2 currentScreen = currentProjected.xy * aspectVec;\n  vec2 nextScreen = (nextProjected.xy / nextProjected.w) * aspectVec;\n  float len = uLwd;\n  vec2 dir = vec2(1.0, 0.0);\n  vPoint = aPoint;\n  vLength = length(nextScreen - currentScreen)/2.0;\n  vLength = vLength/(vLength + len);\n  if (vLength > 0.0) {\n    dir = normalize(nextScreen - currentScreen);\n  }\n  vec2 normal = vec2(-dir.y, dir.x);\n  dir.x /= uAspect;\n  normal.x /= uAspect;\n  vec4 offset = vec4(len*(normal*aPoint.x*aPoint.y - dir), 0.0, 0.0);\n  gl_Position = currentProjected + offset;\n#endif\n  \n#ifdef IS_BRUSH\n  gl_Position = vec4(aPos, 1.);\n#endif\n}","fragmentShader":"#line 2 2\n// File 2 is the fragment shader\n#ifdef GL_ES\n#ifdef GL_FRAGMENT_PRECISION_HIGH\nprecision highp float;\n#else\nprecision mediump float;\n#endif\n#endif\nvarying vec4 vCol; // carries alpha\nvarying vec4 vPosition;\n#if defined(HAS_TEXTURE) || defined (IS_TEXT)\nvarying vec2 vTexcoord;\nuniform sampler2D uSampler;\n#endif\n\n#ifdef HAS_FOG\nuniform int uFogMode;\nuniform vec3 uFogColor;\nuniform vec4 uFogParms;\n#endif\n\n#if defined(IS_LIT) && !defined(FIXED_QUADS)\nvarying vec4 vNormal;\n#endif\n\n#if NCLIPPLANES > 0\nuniform vec4 vClipplane[NCLIPPLANES];\n#endif\n\n#if NLIGHTS > 0\nuniform mat4 mvMatrix;\n#endif\n\n#ifdef IS_LIT\nuniform vec3 emission;\nuniform float shininess;\n#if NLIGHTS > 0\nuniform vec3 ambient[NLIGHTS];\nuniform vec3 specular[NLIGHTS]; // light*material\nuniform vec3 diffuse[NLIGHTS];\nuniform vec3 lightDir[NLIGHTS];\nuniform bool viewpoint[NLIGHTS];\nuniform bool finite[NLIGHTS];\n#endif\n#endif // IS_LIT\n\n#ifdef IS_TWOSIDED\nuniform bool front;\nvarying float normz;\n#endif\n\n#ifdef FAT_LINES\nvarying vec2 vPoint;\nvarying float vLength;\n#endif\n\n#ifdef USE_ENVMAP\nvarying vec3 vReflection;\n#endif\n\nvoid main(void) {\n  vec4 fragColor;\n#ifdef FAT_LINES\n  vec2 point = vPoint;\n  bool neg = point.y < 0.0;\n  point.y = neg ? (point.y + vLength)/(1.0 - vLength) :\n                 -(point.y - vLength)/(1.0 - vLength);\n#if defined(IS_TRANSPARENT) && defined(IS_LINESTRIP)\n  if (neg && length(point) <= 1.0) discard;\n#endif\n  point.y = min(point.y, 0.0);\n  if (length(point) > 1.0) discard;\n#endif // FAT_LINES\n  \n#ifdef ROUND_POINTS\n  vec2 coord = gl_PointCoord - vec2(0.5);\n  if (length(coord) > 0.5) discard;\n#endif\n  \n#if NCLIPPLANES > 0\n  for (int i = 0; i < NCLIPPLANES; i++)\n    if (dot(vPosition, vClipplane[i]) < 0.0) discard;\n#endif\n    \n#ifdef FIXED_QUADS\n    vec3 n = vec3(0., 0., 1.);\n#elif defined(IS_LIT)\n    vec3 n = normalize(vNormal.xyz);\n#endif\n    \n#ifdef IS_TWOSIDED\n    if ((normz <= 0.) != front) discard;\n#endif\n\n#ifdef IS_LIT\n    vec3 eye = normalize(-vPosition.xyz/vPosition.w);\n    vec3 lightdir;\n    vec4 colDiff;\n    vec3 halfVec;\n    vec4 lighteffect = vec4(emission, 0.);\n    vec3 col;\n    float nDotL;\n#ifdef FIXED_QUADS\n    n = -faceforward(n, n, eye);\n#endif\n    \n#if NLIGHTS > 0\n    // Simulate two-sided lighting\n    if (n.z < 0.0)\n      n = -n;\n    for (int i=0;i<NLIGHTS;i++) {\n      colDiff = vec4(vCol.rgb * diffuse[i], vCol.a);\n      lightdir = lightDir[i];\n      if (!viewpoint[i]) {\n        if (finite[i]) {\n          lightdir = (mvMatrix * vec4(lightdir, 1.)).xyz;\n        } else {\n          lightdir = (mvMatrix * vec4(lightdir, 0.)).xyz;\n        }\n      }\n      if (!finite[i]) {\n        halfVec = normalize(lightdir + eye);\n      } else {\n        lightdir = normalize(lightdir - vPosition.xyz/vPosition.w);\n        halfVec = normalize(lightdir + eye);\n      }\n      col = ambient[i];\n      nDotL = dot(n, lightdir);\n      col = col + max(nDotL, 0.) * colDiff.rgb;\n      col = col + pow(max(dot(halfVec, n), 0.), shininess) * specular[i];\n      lighteffect = lighteffect + vec4(col, colDiff.a);\n    }\n#endif\n    \n#else // not IS_LIT\n    vec4 colDiff = vCol;\n    vec4 lighteffect = colDiff;\n#endif\n    \n#ifdef IS_TEXT\n    vec4 textureColor = lighteffect*texture2D(uSampler, vTexcoord);\n#endif\n    \n#ifdef HAS_TEXTURE\n\n// These calculations use the definitions from \n// https://docs.gl/gl3/glTexEnv\n\n#ifdef USE_ENVMAP\n    float m = 2.0 * sqrt(dot(vReflection, vReflection) + 2.0*vReflection.z + 1.0);\n    vec4 textureColor = texture2D(uSampler, vReflection.xy / m + vec2(0.5, 0.5));\n#else\n    vec4 textureColor = texture2D(uSampler, vTexcoord);\n#endif\n\n#ifdef TEXTURE_rgb\n\n#if defined(TEXMODE_replace) || defined(TEXMODE_decal)\n    textureColor = vec4(textureColor.rgb, lighteffect.a);\n#endif \n\n#ifdef TEXMODE_modulate\n    textureColor = lighteffect*vec4(textureColor.rgb, 1.);\n#endif\n\n#ifdef TEXMODE_blend\n    textureColor = vec4((1. - textureColor.rgb) * lighteffect.rgb, lighteffect.a);\n#endif\n\n#ifdef TEXMODE_add\n    textureColor = vec4(lighteffect.rgb + textureColor.rgb, lighteffect.a);\n#endif\n\n#endif //TEXTURE_rgb\n        \n#ifdef TEXTURE_rgba\n\n#ifdef TEXMODE_replace\n// already done\n#endif \n\n#ifdef TEXMODE_modulate\n    textureColor = lighteffect*textureColor;\n#endif\n\n#ifdef TEXMODE_decal\n    textureColor = vec4((1. - textureColor.a)*lighteffect.rgb) +\n                     textureColor.a*textureColor.rgb, \n                     lighteffect.a);\n#endif\n\n#ifdef TEXMODE_blend\n    textureColor = vec4((1. - textureColor.rgb) * lighteffect.rgb,\n                    lighteffect.a*textureColor.a);\n#endif\n\n#ifdef TEXMODE_add\n    textureColor = vec4(lighteffect.rgb + textureColor.rgb,\n                    lighteffect.a*textureColor.a);\n#endif\n    \n#endif //TEXTURE_rgba\n    \n#ifdef TEXTURE_alpha\n    float luminance = dot(vec3(1.,1.,1.),textureColor.rgb)/3.;\n\n#if defined(TEXMODE_replace) || defined(TEXMODE_decal)\n    textureColor = vec4(lighteffect.rgb, luminance);\n#endif \n\n#if defined(TEXMODE_modulate) || defined(TEXMODE_blend) || defined(TEXMODE_add)\n    textureColor = vec4(lighteffect.rgb, lighteffect.a*luminance);\n#endif\n \n#endif // TEXTURE_alpha\n    \n// The TEXTURE_luminance values are not from that reference    \n#ifdef TEXTURE_luminance\n    float luminance = dot(vec3(1.,1.,1.),textureColor.rgb)/3.;\n\n#if defined(TEXMODE_replace) || defined(TEXMODE_decal)\n    textureColor = vec4(luminance, luminance, luminance, lighteffect.a);\n#endif \n\n#ifdef TEXMODE_modulate\n    textureColor = vec4(luminance*lighteffect.rgb, lighteffect.a);\n#endif\n\n#ifdef TEXMODE_blend\n    textureColor = vec4((1. - luminance)*lighteffect.rgb,\n                        lighteffect.a);\n#endif\n\n#ifdef TEXMODE_add\n    textureColor = vec4(luminance + lighteffect.rgb, lighteffect.a);\n#endif\n\n#endif // TEXTURE_luminance\n \n    \n#ifdef TEXTURE_luminance_alpha\n    float luminance = dot(vec3(1.,1.,1.),textureColor.rgb)/3.;\n\n#if defined(TEXMODE_replace) || defined(TEXMODE_decal)\n    textureColor = vec4(luminance, luminance, luminance, textureColor.a);\n#endif \n\n#ifdef TEXMODE_modulate\n    textureColor = vec4(luminance*lighteffect.rgb, \n                        textureColor.a*lighteffect.a);\n#endif\n\n#ifdef TEXMODE_blend\n    textureColor = vec4((1. - luminance)*lighteffect.rgb,\n                        textureColor.a*lighteffect.a);\n#endif\n\n#ifdef TEXMODE_add\n    textureColor = vec4(luminance + lighteffect.rgb, \n                        textureColor.a*lighteffect.a);\n\n#endif\n\n#endif // TEXTURE_luminance_alpha\n    \n    fragColor = textureColor;\n\n#elif defined(IS_TEXT)\n    if (textureColor.a < 0.1)\n      discard;\n    else\n      fragColor = textureColor;\n#else\n    fragColor = lighteffect;\n#endif // HAS_TEXTURE\n    \n#ifdef HAS_FOG\n    // uFogParms elements: x = near, y = far, z = fogscale, w = (1-sin(FOV/2))/(1+sin(FOV/2))\n    // In Exp and Exp2: use density = density/far\n    // fogF will be the proportion of fog\n    // Initialize it to the linear value\n    float fogF;\n    if (uFogMode > 0) {\n      fogF = (uFogParms.y - vPosition.z/vPosition.w)/(uFogParms.y - uFogParms.x);\n      if (uFogMode > 1)\n        fogF = mix(uFogParms.w, 1.0, fogF);\n      fogF = fogF*uFogParms.z;\n      if (uFogMode == 2)\n        fogF = 1.0 - exp(-fogF);\n      // Docs are wrong: use (density*c)^2, not density*c^2\n      // https://gitlab.freedesktop.org/mesa/mesa/-/blob/master/src/mesa/swrast/s_fog.c#L58\n      else if (uFogMode == 3)\n        fogF = 1.0 - exp(-fogF*fogF);\n      fogF = clamp(fogF, 0.0, 1.0);\n      gl_FragColor = vec4(mix(fragColor.rgb, uFogColor, fogF), fragColor.a);\n    } else gl_FragColor = fragColor;\n#else\n    gl_FragColor = fragColor;\n#endif // HAS_FOG\n    \n}","players":[],"webGLoptions":{"preserveDrawingBuffer":true},"fastTransparency":true},"evals":[],"jsHooks":[]}
```
