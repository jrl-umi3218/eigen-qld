Introduction
============

The module is imported as ``eigen_qld``. Eigen matrices and vectors are
accepted as NumPy arrays:

.. code-block:: python

   import numpy as np
   import eigen_qld

   solver = eigen_qld.QLD(1, 0, 0)
   solver.solve(
       np.eye(1),
       np.array([0.0]),
       np.empty((0, 1)),
       np.empty(0),
       np.empty((0, 1)),
       np.empty(0),
       np.array([-1.0]),
       np.array([1.0]),
   )
   print(solver.result())

``QLD`` provides the conventional equality/inequality formulation. The
``QLDDirect`` class exposes the underlying formulation where equality
constraints come first and remaining constraints are expressed as
``A @ x + b >= 0``.

Solver results and multipliers are returned as NumPy-compatible arrays. They
refer to the solver's current result and should not be retained across a
subsequent solve when an independent snapshot is required; use
``numpy.array(result, copy=True)`` for that case.
