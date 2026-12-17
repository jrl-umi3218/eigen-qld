#include <nanobind/eigen/dense.h>
#include <nanobind/nanobind.h>

#include <new>

#include <eigen-qld/QLD.h>
#include <eigen-qld/QLDDirect.h>

namespace nb = nanobind;
namespace Eigen
{

void bind_QldDirect(nb::module_ & m)
{
  nb::class_<QLDDirect>(m, "QLDDirect")
      .def(nb::init<>())
      .def(nb::init<int, int, int, int, int, bool>(), nb::arg("nrvar"), nb::arg("nreq"), nb::arg("nrineq"),
           nb::arg("ldq") = -1, nb::arg("lda") = -1, nb::arg("verbose") = false)
      .def("fdOut", nb::overload_cast<int>(&QLDDirect::fdOut), nb::arg("fd"))
      .def("fdOut", nb::overload_cast<>(&QLDDirect::fdOut, nb::const_))
      .def("verbose", nb::overload_cast<bool>(&QLDDirect::verbose), nb::arg("verbose"))
      .def("verbose", nb::overload_cast<>(&QLDDirect::verbose, nb::const_))
      .def("fail", &QLDDirect::fail)
      .def("problem", &QLDDirect::problem, nb::arg("nrvar"), nb::arg("nreq"), nb::arg("nrineq"), nb::arg("ldq") = -1,
           nb::arg("lda") = -1)
      .def("result", &QLDDirect::result, nb::rv_policy::reference_internal)
      .def("multipliers", &QLDDirect::multipliers, nb::rv_policy::reference_internal)
      .def(
          "solve",
          [](QLDDirect & self, const MatrixXd & Q, const VectorXd & c, const MatrixXd & A, const VectorXd & b,
             const VectorXd & xl, const VectorXd & xu, int nreq, bool isDecomp, double eps)
          { return self.solve(Q, c, A, b, xl, xu, nreq, isDecomp, eps); },
          nb::arg("Q"), nb::arg("c"), nb::arg("A"), nb::arg("b"), nb::arg("xl"), nb::arg("xu"), nb::arg("nreq"),
          nb::arg("isDecomp") = false, nb::arg("eps") = 1e-12);
}

void bind_Qld(nb::module_ & m)
{
  nb::class_<QLD, QLDDirect>(m, "QLD")
      .def(nb::init<>())
      .def(
          "__init__", [](QLD * self, int nrvar, int nreq, int nrineq, bool verbose)
          { new(self) QLD(nrvar, nreq, nrineq, -1, verbose); }, nb::arg("nrvar"), nb::arg("nreq"), nb::arg("nrineq"),
          nb::arg("verbose"))
      .def(nb::init<int, int, int, int, bool>(), nb::arg("nrvar"), nb::arg("nreq"), nb::arg("nrineq"),
           nb::arg("ldq") = -1, nb::arg("verbose") = false)
      .def("problem", &QLD::problem, nb::arg("nrvar"), nb::arg("nreq"), nb::arg("nrineq"), nb::arg("ldq") = -1)
      .def("multipliers", &QLD::multipliers, nb::rv_policy::reference_internal)
      .def(
          "solve",
          [](QLD & self, const MatrixXd & Q, const VectorXd & c, const MatrixXd & Aeq, const VectorXd & beq,
             const MatrixXd & Aineq, const VectorXd & bineq, const VectorXd & xl, const VectorXd & xu, bool isDecomp,
             double eps) { return self.solve(Q, c, Aeq, beq, Aineq, bineq, xl, xu, isDecomp, eps); },
          nb::arg("Q"), nb::arg("C"), nb::arg("Aeq"), nb::arg("Beq"), nb::arg("Aineq"), nb::arg("Bineq"), nb::arg("XL"),
          nb::arg("XU"), nb::arg("isDecomp") = false, nb::arg("eps") = 1e-12);
}

} // namespace Eigen

NB_MODULE(eigen_qld_pywrap, m)
{
  m.doc() = "Python bindings for eigen-qld";
  Eigen::bind_QldDirect(m);
  Eigen::bind_Qld(m);
}
