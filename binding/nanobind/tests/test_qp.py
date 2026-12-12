import numpy as np
import pytest

import eigen_qld


@pytest.fixture
def qp1():
    return {
        "Q": np.eye(6),
        "Aeq": np.array([[1., -1., 1., 0., 3., 1.],
                         [-1., 0., -3., -4., 5., 6.],
                         [2., 5., 3., 0., 1., 0.]]),
        "Beq": np.array([1., 2., 3.]),
        "Aineq": np.array([[0., 1., 0., 1., 2., -1.],
                           [-1., 0., 2., 1., 1., 0.]]),
        "Bineq": np.array([-1., 2.5]),
        "XL": np.array([-1000., -10000., 0., -1000., -1000., -1000.]),
        "XU": np.array([10000., 100., 1.5, 100., 100., 1000.]),
        "C": np.array([1., 2., 3., 4., 5., 6.]),
        "X": np.array([1.7975426, -0.3381487, 0.1633880, -4.9884023, 0.6054943, -3.1155623]),
    }


def solve_qp(qld, qp):
    return qld.solve(
        qp["Q"], qp["C"], qp["Aeq"], qp["Beq"], qp["Aineq"], qp["Bineq"], qp["XL"], qp["XU"]
    )


def test_qld(qp1):
    qld = eigen_qld.QLD(qp1["X"].size, qp1["Beq"].size, qp1["Bineq"].size)
    assert solve_qp(qld, qp1)
    np.testing.assert_allclose(qld.result(), qp1["X"], atol=1e-6)


def test_qld_legacy_verbose_constructor_and_keywords(qp1):
    qld = eigen_qld.QLD(qp1["X"].size, qp1["Beq"].size, qp1["Bineq"].size, True)
    assert qld.verbose()
    assert qld.solve(
        Q=qp1["Q"],
        C=qp1["C"],
        Aeq=qp1["Aeq"],
        Beq=qp1["Beq"],
        Aineq=qp1["Aineq"],
        Bineq=qp1["Bineq"],
        XL=qp1["XL"],
        XU=qp1["XU"],
    )
    np.testing.assert_allclose(qld.result(), qp1["X"], atol=1e-6)


def test_qld_oversized_problem(qp1):
    qld = eigen_qld.QLD(qp1["X"].size, qp1["Beq"].size + 10, qp1["Bineq"].size + 22)
    assert solve_qp(qld, qp1)
    np.testing.assert_allclose(qld.result(), qp1["X"], atol=1e-6)


def test_qld_inequality_bounds(qp1):
    lower = qp1["XL"]
    upper = qp1["XU"]
    aineq = np.vstack([qp1["Aineq"], -np.eye(qp1["X"].size), np.eye(qp1["X"].size)])
    bineq = np.concatenate([qp1["Bineq"], -lower, upper])
    qld = eigen_qld.QLD(qp1["X"].size, qp1["Beq"].size, bineq.shape[0])
    assert qld.solve(
        qp1["Q"],
        qp1["C"],
        qp1["Aeq"],
        qp1["Beq"],
        aineq,
        bineq,
        np.full(qp1["X"].size, -np.inf),
        np.full(qp1["X"].size, np.inf),
    )
    np.testing.assert_allclose(qld.result(), qp1["X"], atol=1e-6)


def test_qld_direct(qp1):
    constraints = np.vstack([qp1["Aeq"], qp1["Aineq"]])
    values = np.concatenate([qp1["Beq"], qp1["Bineq"]])
    qld = eigen_qld.QLDDirect(qp1["X"].size, qp1["Beq"].size, qp1["Bineq"].size)
    qld.fdOut(6)
    assert qld.fdOut() == 6
    assert qld.solve(qp1["Q"], qp1["C"], -constraints, values, qp1["XL"], qp1["XU"], qp1["Beq"].size)
    np.testing.assert_allclose(qld.result(), qp1["X"], atol=1e-6)
    assert qld.fail() == 0
