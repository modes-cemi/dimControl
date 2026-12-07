# 3D geometric processing for dimensional control with dimControl

## Introduction

`dimControl` provides tools for the geometric processing of
three-dimensional point clouds and triangular meshes, with particular
application to dimensional inspection.

This vignette illustrates a reproducible workflow for the processing of
3D geometric data using a reference CAD model included in the package as
an example. A synthetic point cloud is first generated from the
reference geometry to reproduce a simplified 3D scanning scenario. The
object points are then separated from the supporting floor and used to
reconstruct a triangular surface.

The reconstructed mesh is subsequently processed to identify and
classify relevant geometric components according to their
characteristics. Finally, the object boundary is extracted, cleaned, and
segmented, and its corners are identified. The reconstructed base is
then compared with the reference CAD model to evaluate corner coordinate
deviations and side length differences.

The workflow therefore covers:

- Simulation and preprocessing of a 3D point cloud.
- Reconstruction of a surface from a point cloud.
- Identification and classification of geometric components.
- Extraction, cleaning, and segmentation of boundaries.
- Detection of boundary corners.
- Dimensional comparison with the reference CAD model.

``` r
library(dimControl)
## Loading required package: Rvcg
## dimControl: Tools for 3D Geometric Processing and Dimensional Analysis,
##   version 0.1.1.
##   Developed by the MODES-CEMI research group.
##   Type `help(package = "dimControl")` for an overview
##   or visit https://modes-cemi.github.io/dimControl/.
```

The [`Rvcg`](https://cran.r-project.org/package=Rvcg) package provides
tools for processing triangular meshes, including the computation of
face normals and barycentres.

Additionally, [`rgl`](https://dmurdoch.github.io/rgl/) package could be
used for interactive 3D visualizations, joint with the
[`legendplot`](https://rubenfcasal.github.io/legendplot/) package, which
provides complementary tools, including functions for adding legends to
graphical representations, managing the 3D display and adjusting the
viewpoint.

``` r
library(rgl)
library(legendplot)
```

The
[`legendplot::new3d()`](https://rubenfcasal.github.io/legendplot/reference/new3d.html)
function can be used to initialize or reset the 3D display.

## Reference geometry

A dimensional control workflow may include a reference geometry, such as
a theoretical CAD model, when one is available. However, a reference CAD
model is not required to use the geometric processing and measurement
tools provided by `dimControl`.

When available, a CAD model can provide the theoretical reference
geometry for dimensional measurements and can subsequently be compared
with the corresponding geometry reconstructed from the inspected object.

In this vignette, the cad object contains a panel model represented as a
triangular mesh, which is used to illustrate the workflow.

``` r
# Use `open3d()` or `new3d()` to open a new device
shade3d(cad, col = "lightgray")
```

## Simulating a 3D point cloud from the CAD model

In a real dimensional inspection workflow, the geometry of the object to
be inspected can be acquired using a 3D scanning system, producing a
point cloud that represents its measured surface. Depending on the
acquisition conditions, the resulting point cloud may also contain
points belonging to the surrounding environment.

For this reproducible example, a synthetic point cloud is generated from
the reference geometry using
[`simulateCloud()`](https://modes-cemi.github.io/dimControl/reference/simulateCloud.md).
The simulated point cloud contains points corresponding to the surface
of the panel and the supporting floor, reproducing a simplified 3D
scanning scenario.

Point clouds can be very large, containing up to hundreds of millions of
points. However, a smaller point cloud is used in this example to reduce
memory requirements and computational time, particularly during package
checks.

``` r
set.seed(123)
cloud <- simulateCloud(mesh = cad, n = 1e5, rgen = rtnorm, mean = 0, sd = 0.2,
                       a = -0.5, b = 0.5, floor = list(n = 5e3, gap = 2, margin = 20))
str(cloud)
##  num [1:105000, 1:3] 743.5 58.2 366.4 494.2 209.3 ...
##  - attr(*, "dimnames")=List of 2
##   ..$ : NULL
##   ..$ : chr [1:3] "X" "Y" "Z"
```

The resulting point cloud is stored as a numeric matrix with three
columns (X, Y, Z), representing the spatial coordinates of each point.
Each row corresponds to a single point in the simulated cloud.

## Point cloud preprocessing

The simulated point cloud contains points belonging to the object and
its surrounding environment, in this case, the floor. Before surface
reconstruction, the point cloud is preprocessed to isolate the points
belonging to the object.

When the object and unwanted elements of the surrounding environment
occupy different ranges along a coordinate axis, they can be separated
by analyzing the distribution of that coordinate. The
[`findModes()`](https://modes-cemi.github.io/dimControl/reference/findModes.md)
function identifies modes and valleys in this distribution, which can be
used to determine a threshold for separating the components.

In this example, the Z coordinate is used to separate the object from
the floor.

``` r
modesZ <- findModes(x = cloud[, 3], bw = 0.01, q1 = 0.97)
```

![](dimControl_files/figure-html/find-modes-1.png)

``` r
modesZ
##            left        mode      right
## mode1 -3.029054 -2.42108463  -1.205146
## mode2 -1.407802  0.01079267   2.037357
## mode3 98.299167 99.92041839 100.528388
```

The selected threshold is then used to classify each point as belonging
to either the object or the floor.

``` r
component <- factor(cloud[, 3] > modesZ[1, "right"], labels = c("floor", "object"))
table(component)
## component
##  floor object 
##   5000 100000
```

The resulting factor identifies the component associated with each point
in `cloud`. The segmented point cloud is represented below, with object
points shown in green and floor points in red.

``` r
fpoints3d(cloud, f = component, decorate = FALSE, alpha = 0.2, legend.lab = "Component", 
          legend.zoom = 1)
```

![](dimControl_files/figure-html/show-segmentation-1.png)

The object points are retained for the subsequent surface
reconstruction.

## Reconstructing the object surface

After separating the object from the surrounding environment, the object
point cloud is used to reconstruct a triangular surface. The
[`createMesh()`](https://modes-cemi.github.io/dimControl/reference/createMesh.md)
function performs linear binning of the point cloud and generates an
isosurface using the Marching Cubes algorithm.

In this example, the known CAD dimensions are provided through the
`refDim` argument. These dimensions are used as a reference for the
spatial coverage of the reconstructed surface. If `refDim` is not
provided, the dimensions are estimated directly from the point cloud.

In addition, `addZero = TRUE` adds zero-valued layers at the boundaries
of the binning grid in the X and Z directions to facilitate surface
closure.

``` r
object <- cloud[component == "object", ] # Object cloud
refDim <- apply(boundingBox(cad), 1, diff) # CAD dimensions
mesh <- createMesh(cloud = object, resBin = c(8, 8, 4), lowTol = 1e-2, trunc = 3, 
                   refDim = refDim)
```

The resulting triangular mesh represents the reconstructed surface of
the object.

``` r
shade3d(mesh, col = "lightgray")
```

![](dimControl_files/figure-html/show-reconstructed-mesh-1.png)

## Classification of object components

The reconstructed mesh can be further processed to identify geometric
components based on their characteristics. In this example, the object
consists of a base and several reinforcements, which can be identified
by the orientation and spatial distribution of their triangular faces.

First, the normal vectors and barycentres of the triangular faces are
calculated.

``` r
normals <- vcgFaceNormals(mesh)
bary <- vcgBary(mesh)
```

### Identification of vertical and horizontal faces

The orientation of each face relative to the X axis is characterized by
the angle between its normal vector and this axis. Vertical faces are
identified using an angular tolerance.

``` r
# Compute angles relative to the X axis
angleX <- angleAxis(v = normals, dim = 1, negative = TRUE)

# Angular tolerance
tolAngleX <- 60

# Identify vertical faces
isVertical <- angleX < tolAngleX | angleX > (180 - tolAngleX)
```

The resulting classification is shown below.

``` r
fshade3d(mesh, as.factor(isVertical), legend.lab = "Vertical", legend.zoom = 1, lit = FALSE)
```

![](dimControl_files/figure-html/show-vertical-faces-1.png)

Horizontal faces can be identified in a similar way. The angle between
each face normal and the Z axis is calculated, and a corresponding
angular tolerance is used to classify the faces as horizontal.

``` r
# Compute angles relative to the Z axis
angleZ <- angleAxis(v = normals, dim = 3)
# Angular tolerance
tolAngleZ <- 40
# Identify horizontal faces
isHorizontal <- angleZ < tolAngleZ
# Represent horizontal faces
# fshade3d(mesh, as.factor(isHorizontal), legend.lab = "Horizontal", lit = FALSE)
```

### Identification of base faces

Faces belonging to the object base are initially identified by selecting
horizontal faces whose barycentres lie below a specified threshold along
the Z axis.

``` r
# Identify faces belonging to the object base
tolZ <- 5
isBase <- isHorizontal & bary[, 3] < tolZ
```

The faces satisfying both conditions are represented below.

``` r
fshade3d(mesh, as.factor(isBase), legend.lab = "Base", legend.zoom = 1, lit = FALSE)
```

![](dimControl_files/figure-html/show-base-faces-1.png)

### Identification and classification of reinforcements

To classify the object components, the reinforcements are first located
using the spatial distribution of the barycentres of approximately
vertical faces along the X axis. The modes of this distribution define
the intervals associated with each reinforcement.

``` r
# Identify the intervals along the X axis associated with the reinforcements
modesX <- findModes(x = bary[isVertical, 1], bw = 8, q1 = 0.97)
```

![](dimControl_files/figure-html/identify-reinforcements-1.png)

``` r

# Number of detected reinforcements
nReinforcements <- nrow(modesX)
nReinforcements
## [1] 2
```

Once the intervals along the X axis have been identified, the triangular
faces associated with each reinforcement are selected and grouped into
connected components.

An alternative approach would be to use
[`Rvcg::vcgIsolated()`](https://rdrr.io/pkg/Rvcg/man/vcgIsolated.html)
to separate disconnected mesh components. However, this approach
involves creating separate mesh objects, which may increase memory usage
when working with large meshes.

Instead,
[`splitTrianglesInd()`](https://modes-cemi.github.io/dimControl/reference/splitTrianglesInd.md)
identifies connected components based on shared triangle edges and
returns their triangle indices without creating additional meshes. The
[`filterMeshComponents()`](https://modes-cemi.github.io/dimControl/reference/filterMeshComponents.md)
function then retains components containing at least a specified number
of triangles.

This approach avoids unnecessary duplication of mesh data. The
`component` vector is initialized using the previously identified base
faces, with all other triangles labelled as `"other"`. The corresponding
reinforcement labels are then assigned to the selected triangles.

``` r
# Initialize triangle classification
component <- ifelse(isBase, "base", "other")

for (i in seq_len(nReinforcements)) {
  # Select triangles within the current reinforcement interval
  ind <- bary[, 1] > modesX[i, "left"] & bary[, 1] < modesX[i, "right"] &
         (isVertical | bary[, 3] > tolZ)

  # Create a temporary mesh containing the selected triangles
  candidateMesh <- mesh
  candidateMesh$it <- mesh$it[, ind]

  # Identify connected triangle components
  components <- splitTrianglesInd(mesh = candidateMesh)
  
  # Retain components with at least 1000 triangles
  filtered <- filterMeshComponents(comps = components, minSize = 1000)
  
  # Assign reinforcement labels to the original triangle indices
  component[which(ind)[filtered]] <- paste0("reinforcement", i)
}
```

The resulting classification identifies the triangular faces belonging
to the base and to each reinforcement.

``` r
fshade3d(mesh, as.factor(component), legend.lab = "Component", legend.zoom = 1,
         lit = FALSE)
```

![](dimControl_files/figure-html/show-classified-components-1.png)

## Vertical alignment

The reconstructed surface may exhibit geometric deviations from the
original CAD model due to the discretisation of the point cloud and the
isosurface reconstruction process. These deviations may be more
pronounced when using a coarse binning grid.

To establish a common vertical reference, the reconstructed mesh is
translated along the Z axis using the median Z coordinate of the
barycentres of the base triangles. This provides a robust estimate of
the base height.

``` r
orig_z <- median(bary[isBase, 3])
mesh <- translate3d(mesh, 0, 0, -orig_z)
bary[, 3] <- bary[, 3] - orig_z
```

This translation preserves the shape and dimensions of the reconstructed
mesh.

## Boundary extraction and processing

The functions presented in this section can be used to extract and
process boundaries from different regions of a 3D mesh. In this example,
the aim is to obtain a clean, ordered outer boundary of the object base.

### Extraction of the original boundary

The triangles classified as `base` are selected from the original mesh.
The
[`getBoundarySegments()`](https://modes-cemi.github.io/dimControl/reference/getBoundarySegments.md)
function is then used to extract their boundary edges, returning a
matrix containing the vertex indices defining each edge
(`returnMesh = FALSE` by default).

``` r
# Create a mesh containing the base triangles
baseMesh <- mesh
baseMesh$it <- mesh$it[ , component == "base"]

# Extract the original boundary vertex indices
iBoundary <- getBoundarySegments(baseMesh)
```

The extracted boundary is shown below. In this example, it also contains
segments associated with the intersections between the base and the
reinforcements.

``` r
shade3d(baseMesh, col = "lightgray", alpha = 0.4)
shade3d(mesh3d(vertices = baseMesh$vb, segments = iBoundary), lwd = 3, col = "red")
```

![](dimControl_files/figure-html/show-original-base-boundary-1.png)

### Cleaning and ordering the boundary

In this example, the reinforcements are attached to the object base,
creating intersections that appear as additional segments in the
extracted boundary. These segments must be removed to recover the outer
contour of the base.

The
[`cleanBoundarySegments()`](https://modes-cemi.github.io/dimControl/reference/cleanBoundarySegments.md)
function allows unwanted segments to be removed through the optional
`excludeVert` argument. When provided, segments whose two endpoints
belong to the specified vertices are excluded. In this case, these
vertices are identified as those shared by the base and the
reinforcements, using the triangle classification stored in `component`.

The function also removes redundant connections, unusually long segments
and small connected groups, and reconnects disconnected endpoints.
Setting `order = TRUE` additionally orders the resulting segments
according to their connectivity.

``` r
# Identify shared vertices belonging to the base and reinforcements
vIntersection <- intersect(mesh$it[, component == "base"], 
                           mesh$it[, grepl("^reinforcement", component)])

# Clean, reconnect and order the boundary segments
iBoundary <- cleanBoundarySegments(iBorder = iBoundary, baseMesh = baseMesh,
                                   excludeVert = vIntersection, order = TRUE)
```

The resulting cleaned and ordered boundary is shown below.

``` r
shade3d(baseMesh, col = "lightgray", alpha = 0.4)
shade3d(mesh3d(vertices = baseMesh$vb, segments = iBoundary), lwd = 3, col = "red")
```

![](dimControl_files/figure-html/show-clean-base-boundary-1.png)

### Identification of the base corners

In this example, the base is approximately rectangular and aligned with
the X and Y axes. The four corners are identified using the
[`detectCorners()`](https://modes-cemi.github.io/dimControl/reference/detectCorners.md)
function.

This function computes the convex hull of the boundary vertices and
defines four reference corners using the minimum and maximum X and Y
coordinates. The closest convex hull vertex to each reference corner is
then selected using Euclidean distance. The resulting corners are
labelled A (bottom-left), B (bottom-right), C (top-right), and D
(top-left).

``` r
# Extract the ordered boundary vertex indices
iBoundaryVertices <- iBoundary[1, ]

# Extract the XY coordinates of the boundary vertices
boundaryXY <- t(baseMesh$vb[1:2, iBoundaryVertices])

# Identify the four corners
iCorner <- detectCorners(boundaryXY)

# Extract the corresponding mesh vertex indices
iCornerVertices <- iBoundaryVertices[iCorner]

# Extract mesh corner coordinates
corners <- baseMesh$vb[1:3, iBoundaryVertices[iCorner]]
rownames(corners) <- c("X", "Y", "Z")
colnames(corners) <- names(iCorner)
```

The vector `iCorner` contains the positions of the four corners in the
ordered boundary sequence, while `iCornerVertices` contains their
corresponding vertex indices in the original mesh.

``` r
shade3d(baseMesh, col = "lightgray", alpha = 0.4)
shade3d(mesh3d(vertices = baseMesh$vb, segments = iBoundary), lwd = 3, col = "red")
points3d(t(corners), size = 9)
```

![](dimControl_files/figure-html/show-base-corners-1.png)

### Segmentation of the base boundary

The identified corners are used to divide the ordered boundary into four
sides. Each side contains the consecutive edges between two adjacent
corners, including the side connecting the last corner to the first.

``` r
# Order the corner positions 
iCornerOrdered <- sort(iCorner)
n <- ncol(iBoundary)

# Identify the boundary edge indices for each side
sideLimits <- list(
  iCornerOrdered[1]:(iCornerOrdered[2] - 1),
  iCornerOrdered[2]:(iCornerOrdered[3] - 1),
  iCornerOrdered[3]:(iCornerOrdered[4] - 1),
  c(iCornerOrdered[4]:n, seq_len(iCornerOrdered[1] - 1))
)

# Extract the vertex indices defining the edges of each side
boundarySides <- lapply(sideLimits, function(ind) iBoundary[, ind])
```

The four sides of the base boundary are represented below in different
colors.

``` r
shade3d(baseMesh, col = "lightgray", alpha = 0.4)
color <- c("red", "blue", "green", "darkviolet")
for (i in seq_len(4)) {
  shade3d(mesh3d(vertices = baseMesh$vb, segments = boundarySides[[i]]),
                 col = color[i], lwd = 3)
}
```

![](dimControl_files/figure-html/show-segmented-base-boundary-1.png)

## Dimensional inspection results

The reconstructed mesh can be used to evaluate the dimensions of the
base against the reference CAD model. All coordinates and lengths are
expressed in millimetres (mm).

### Point coordinate comparison

The nominal coordinates of the four base corners are obtained directly
from the CAD model using
[`detectCorners()`](https://modes-cemi.github.io/dimControl/reference/detectCorners.md).
After vertical alignment, the reconstructed and nominal corner
coordinates are compared using
[`comparePoints()`](https://modes-cemi.github.io/dimControl/reference/comparePoints.md),
which computes the coordinate differences (DX, DY and DZ) as the
reconstructed mesh coordinates minus the CAD coordinates, as well as the
Euclidean distance between each pair of corresponding points.

``` r
# Detect nominal CAD corners
cadVertices <- asEuclidean2(cad$vb)
iCornerCAD <- detectCorners(t(cadVertices[1:2, ]))
cornerCAD <- cadVertices[, iCornerCAD]
colnames(cornerCAD) <- names(iCornerCAD)

# Compare point coordinates
deviations <- comparePoints(corners, cornerCAD)

knitr::kable(deviations, digits = 3,
             caption = "Coordinate deviations and Euclidean distances (mm).")
```

| Point |     DX |     DY |     DZ | Distance |
|:------|-------:|-------:|-------:|---------:|
| A     | -0.346 | -0.476 | -0.042 |    0.590 |
| B     |  0.301 | -0.476 | -0.042 |    0.565 |
| C     |  0.301 |  0.323 | -0.042 |    0.444 |
| D     | -0.346 |  0.323 | -0.042 |    0.475 |

Coordinate deviations and Euclidean distances (mm).

The coordinate deviations along the X, Y and Z axes are plotted using
[`plotDeviations()`](https://modes-cemi.github.io/dimControl/reference/plotDeviations.md).

``` r
plotDeviations(deviations, id = "Point", variables = c("DX", "DY", "DZ")) +
  ggplot2::labs(
    title = "Corner coordinate deviations",
    x = "Corner",
    y = "Deviation (mm)",
    fill = "Coordinate"
  )
```

![](dimControl_files/figure-html/plot-point-deviations-1.png)

After vertical alignment, the four reconstructed corners lie
approximately 0.042 mm below their nominal CAD positions. The deviations
along the X and Y axes indicate a slight expansion of the reconstructed
base relative to the nominal CAD geometry.

### Base dimensions

The lengths of the four sides of the base are compared using
[`compareSegmentLengths()`](https://modes-cemi.github.io/dimControl/reference/compareSegmentLengths.md).
The function computes the Euclidean distance between the endpoints of
each side in both the reconstructed mesh and the reference CAD model.
Length differences are calculated by subtracting the nominal CAD lengths
from the reconstructed lengths.

``` r
# Define base sides
segments <- rbind(
  AB = c("A", "B"),
  BC = c("B", "C"),
  CD = c("C", "D"),
  DA = c("D", "A")
)

# Compare side lengths
baseDimensions <- compareSegmentLengths(corners, cornerCAD, segments)

knitr::kable(baseDimensions, digits = 3,
  col.names = c("Side", "Mesh (mm)", "CAD (mm)", "Difference (mm)"),
  caption = "Comparison of mesh and nominal CAD dimensions."
)
```

| Side | Mesh (mm) | CAD (mm) | Difference (mm) |
|:-----|----------:|---------:|----------------:|
| AB   |   900.647 |      900 |           0.647 |
| BC   |   500.800 |      500 |           0.800 |
| CD   |   900.647 |      900 |           0.647 |
| DA   |   500.800 |      500 |           0.800 |

Comparison of mesh and nominal CAD dimensions.

Positive differences indicate dimensions larger than the nominal CAD
values, whereas negative differences indicate smaller dimensions.

The side length deviations are plotted using
[`plotDeviations()`](https://modes-cemi.github.io/dimControl/reference/plotDeviations.md).

``` r
plotDeviations(baseDimensions, id = "Segment", variables = "Difference") +
  ggplot2::labs(
    title = "Side length deviations from the CAD model",
    x = "Side",
    y = "Length deviation (mm)"
  )
```

![](dimControl_files/figure-html/plot-dimensional-deviations-1.png)

All four sides of the reconstructed base are slightly longer than their
nominal CAD counterparts, with deviations of approximately 0.647 mm
along the X axis and 0.800 mm along the Y axis.

## Further help

See the function [reference
pages](https://modes-cemi.github.io/dimControl/reference/) for the full
list of arguments and additional examples.
