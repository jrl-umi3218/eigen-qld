project = "eigen-qld"
copyright = "2026, CNRS-AIST JRL, LIRMM"
author = "CNRS-AIST JRL, LIRMM"
release = "1.2.7"

extensions = ["sphinx.ext.autodoc"]
templates_path = ["_templates"]
exclude_patterns = []

html_theme = "sphinx_book_theme"
html_theme_options = {
    "repository_url": "https://github.com/jrl-umi3218/eigen-qld",
    "use_repository_button": True,
    "use_download_button": False,
}
html_title = ""
html_static_path = ["_static"]
autodoc_typehints = "description"
