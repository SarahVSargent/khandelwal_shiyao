# Symmetric-Truss-Geometry-Data
This repository contains the numerical data required to reproduce the optimization results for the four primary structural examples presented in the paper titled "Group-Theoretic Approaches to Optimizing Discrete Symmetric Structures: Simple/Multiple Eigenmode Classification and Tracking" by Shiyao Sun and Kapil Khandelwal. The data structure is designed to preserve the geometric, connectivity, and symmetry properties of each truss system.

## 1. File Inventory

The following `.mat` files are provided in the dataset:

| File Name | Structural Example | Symmetry Group |
| :--- | :--- | :--- |
| `TrussDome_Data.mat` | Truss Dome | Dihedral ($C_{nv}$) |
| `SierpińskiTetrahedralTruss_Data.mat` | Sierpiński Tetrahedral Truss | Tetrahedral ($T_d$) |
| `OctahedralTilingTruss_Data.mat` | Octahedral Tiling Truss | Octahedral ($O_h$) |
| `IcosidodecahedralTruss_Data.mat` | Icosi-dodecahedral Truss | Icosahedral ($I_h$) |

---

## 2. Variable Definitions

Each `.mat` file contains four core variables that define the truss geometry, boundary conditions, and symmetric design variables.

### `coord` (Matrix: $n_{nodes} \times 3$)
Defines the spatial coordinates of the truss nodes. The length unit is $cm$.
* **Structure:** The $n^{th}$ row corresponds to the coordinates of the node labeled $n$.
* **Columns:** Represents $[x, y, z]$ coordinates.

### `conn` (Matrix: $n_{elements} \times 2$)
Defines the connectivity of the truss elements.
* **Structure:** The $m^{th}$ row contains a pair of node indices $[n_1, n_2]$.
* **Logic:** This indicates that the $m^{th}$ element is created by connecting node $n_1$ and node $n_2$.

### `fixity` (Matrix: $3 \times n_{nodes}$)
Indicates the boundary conditions for the $x, y, \text{ and } z$ degrees of freedom (DOF) for each node.
* **Rows:** Row 1 corresponds to $x$-DOF; Row 2 to $y$-DOF; Row 3 to $z$-DOF.
* **Values:**
    * `0`: The degree of freedom is **fixed**.
    * `NaN`: The degree of freedom is **free**.
* **Example:** If `fixity(2, n)` is `NaN`, the $y$-degree of freedom for node $n$ is free.

### `ele_orbits` (Cell Array: $n_{orbit} \times 1$)
Contains the information for symmetry-based design variable assignment. The number of orbits ($n_{orbit}$) equals the number of independent symmetric design variables.
* **Logic:** The $p^{th}$ entry of the cell contains a vector of all element indices mapped to the $p^{th}$ symmetric design variable.
* **Optimization Role:** Elements within the same orbit are updated simultaneously as a single group during optimization to maintain the structure's full point-group symmetry.



---

## 3. Data Mapping Summary

The following table illustrates how these variables are utilized in the structural analysis and optimization pipeline:

| Component | Variable | Functional Role |
| :--- | :--- | :--- |
| **Geometry** | `coord` | Define nodal positions for the global stiffness matrix. |
| **Topology** | `conn` | Establish element-to-node mapping. |
| **Constraints** | `fixity` | Apply Dirichlet boundary conditions. |
| **Symmetry** | `ele_orbits` | Define the linking of design variables for symmetry requirement. |



---

## 4. Usage in MATLAB

To load the data and inspect the symmetry orbits, you can use the following commands:

```matlab
% 1. Load the Icosahedral truss data
load('IcosidodecahedralTruss_Data.mat');

% 2. View coordinates of node 10
node_10_xyz = coord(10, :);

% 3. Check which elements belong to the 5th symmetry orbit
elements_in_orbit_5 = ele_orbits{5};

% 4. Identify fixed degrees of freedom
[dof_type, node_idx] = find(fixity == 0);
