% =========================================================================
% Global Stiffness Matrix Assembly and Static Solver
% Sierpinski Tetrahedral Truss (T_d symmetry)
% =========================================================================
% Coordinates are in cm. Keep E and A consistent with cm (e.g., E in Pa->
% convert, or work fully in cm/N/kg units).

%% --- Load geometry data -------------------------------------------------
load('SierpińskiTetrahedralTruss_Data.mat');   % loads: coord, conn, fixity

n_nodes    = size(coord, 1);    % number of nodes
n_elements = size(conn,  1);    % number of elements
n_dof      = 3 * n_nodes;       % total degrees of freedom (3 per node: x,y,z)

%% --- User-defined material / section properties -------------------------
E = 200e9;   % Elastic modulus    [Pa]  <-- change as needed
A = 1e-4;    % Cross-section area [m^2] <-- change as needed
% NOTE: coord is in cm. If E is in Pa (N/m^2) and A is in m^2,
%       convert coord to meters below so units are consistent.
coord_m = coord * 1e-2;   % cm -> m

%% --- Assemble global stiffness matrix K (n_dof x n_dof) ----------------
K = zeros(n_dof, n_dof);

for e = 1:n_elements
    n1 = conn(e, 1);
    n2 = conn(e, 2);

    % Nodal coordinates (meters)
    x1 = coord_m(n1, :);
    x2 = coord_m(n2, :);

    % Element vector and length
    d = x2 - x1;
    L = norm(d);            % element length [m]

    % Direction cosines
    cx = d(1) / L;
    cy = d(2) / L;
    cz = d(3) / L;

    % 6x1 transformation vector; ke = (EA/L) * t*t'
    t = [cx; cy; cz; -cx; -cy; -cz];

    % 6x6 element stiffness matrix in global coordinates
    ke = (E * A / L) * (t * t');

    % Global DOF indices for nodes n1 and n2
    %   DOF ordering: [ n_x, n_y, n_z ] for each node in node-number order
    dofs = [ 3*n1-2,  3*n1-1,  3*n1, ...
             3*n2-2,  3*n2-1,  3*n2 ];

    % Scatter ke into K
    K(dofs, dofs) = K(dofs, dofs) + ke;
end

fprintf('Global stiffness matrix assembled: %d x %d\n', n_dof, n_dof);

%% --- Identify free and fixed DOFs from fixity ---------------------------
% fixity is (3 x n_nodes): row 1 = x, row 2 = y, row 3 = z
%   0   -> fixed DOF
%   NaN -> free  DOF
% Reorder to match K's DOF ordering [n1x, n1y, n1z, n2x, n2y, n2z, ...]
fixity_vec = reshape(fixity', [], 1);   % (3*n_nodes x 1), interleaved by node

free_dofs  = find(isnan(fixity_vec));   % indices of free DOFs
fixed_dofs = find(fixity_vec == 0);     % indices of fixed DOFs

fprintf('Free DOFs:  %d\n', numel(free_dofs));
fprintf('Fixed DOFs: %d\n', numel(fixed_dofs));

%% --- Partition K --------------------------------------------------------
% K = [ K_ff  K_fc ]   f = free, c = constrained (fixed)
%     [ K_cf  K_cc ]

K_ff = K(free_dofs,  free_dofs);    % stiffness coupling free-free
K_fc = K(free_dofs,  fixed_dofs);   % stiffness coupling free-fixed

%% --- Define external force vector (user-defined) -----------------------
% f is (n_dof x 1). Set nodal loads here.
% Example: apply a -1000 N load in z on node <i>:
%   f(3*i) = -1000;
f = zeros(n_dof, 1);
% f(3*<node_index>) = -1000;   % <-- set your loads here

%% --- Solve static system ------------------------------------------------
% Assuming zero prescribed displacement at all supports (u_c = 0):
%   K_ff * u_f = f_f - K_fc * u_c  =>  K_ff * u_f = f_f

f_f = f(free_dofs);
u_f = K_ff \ f_f;

% Assemble full displacement vector
u = zeros(n_dof, 1);
u(free_dofs) = u_f;

%% --- Compute reaction forces --------------------------------------------
% R = K * u  (full system); reactions extracted at fixed DOFs
R = K * u;
reactions = R(fixed_dofs);

%% --- Output -------------------------------------------------------------
fprintf('\nMax nodal displacement: %.6e m\n', max(abs(u)));
fprintf('Max reaction force:     %.6e N\n',  max(abs(reactions)));

% Reshape displacements into (n_nodes x 3) for easier inspection
U = reshape(u, 3, n_nodes)';   % rows = nodes, columns = [ux, uy, uz]
