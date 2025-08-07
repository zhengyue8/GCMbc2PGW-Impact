# Contributing to GCMbc2PGW-Impact

First off, thank you for considering contributing to the GCMbc2PGW-Impact project! Your help is greatly appreciated. Every contribution, from reporting a bug to submitting new code, helps us advance open and reproducible climate science.

This document provides guidelines for making contributions.

## How to Contribute

There are many ways to contribute to the project:

### Reporting Bugs
If you find a bug, please report it by opening an issue on our [GitHub Issues](https://github.com/zhengyue8/GCMbc2PGW-Impact/issues) page. Please use the "Bug Report" template and include as much detail as possible, such as:
- A clear and concise description of the problem.
- Steps to reproduce the behavior.
- Expected vs. actual results.
- Your system information (OS, Python version, CDO/NCO versions).
- Any relevant error messages or log files.

### Suggesting Enhancements
If you have an idea for a new feature or an improvement to an existing one, please open an issue using the "Feature Request" template on our [GitHub Issues](https://github.com/zhengyue8/GCMbc2PGW-Impact/issues) page.

### Submitting Code Changes
Code contributions are submitted via [Pull Requests](https://github.com/zhengyue8/GCMbc2PGW-Impact/pulls). All code changes require a review before being merged. Please ensure your changes are well-tested and documented.

### Improving Documentation
Clear documentation is crucial. If you find areas for improvement in our `README` files, guides, or code comments, please don't hesitate to submit a pull request.

## Development Setup

To contribute code, you will need to set up a local development environment.

1.  **Fork the Repository**
    Use the "Fork" button at the top-right of the main project page on GitHub to create your own copy of the repository under your account.

2.  **Clone Your Fork**
    Clone the repository from **your own GitHub account** to your local machine.
    ```bash
    # Replace YOUR-USERNAME with your actual GitHub username
    git clone https://github.com/YOUR-USERNAME/GCMbc2PGW-Impact.git
    cd GCMbc2PGW-Impact
    ```

3.  **Set Up the Development Environment**
    Follow the instructions in `INSTALL.md` to create the necessary Conda environment and install dependencies. We also recommend using pre-commit hooks to ensure code style consistency.
    ```bash
    # Install pre-commit hooks (optional but recommended)
    pip install pre-commit
    pre-commit install
    ```

## Development Workflow

1.  **Create a Feature Branch**
    Create a new branch from `main` for your changes. Please use a descriptive name.
    ```bash
    git checkout -b feature/your-descriptive-feature-name
    ```

2.  **Make Your Changes**
    -   Write your code, following the standards outlined below.
    -   Add or update tests for any new functionality.
    -   Update documentation as needed.

3.  **Test Your Changes**
    Ensure your changes pass all local tests and style checks before submitting.
    ```bash
    # Example commands (you may need to create these test scripts)
    ./run_tests.sh
    ./check_style.sh
    ```

4.  **Commit Your Changes**
    Use the conventional commit format for your commit messages.
    ```bash
    git add .
    git commit -m "feat(pipeline): add new delta calculation method"
    ```

5.  **Push and Create a Pull Request**
    Push your feature branch to your fork and then open a Pull Request on GitHub.
    ```bash
    git push origin feature/your-descriptive-feature-name
    ```

## Coding Standards

### General Guidelines
-   **Code Style**: Follow [PEP 8](https://www.python.org/dev/peps/pep-0008/) for all Python code.
-   **Comments**: Write clear comments that explain the "why," not just the "what."
-   **Documentation**: Keep relevant documentation and docstrings updated.
-   **Testing**: New functionality should be accompanied by new tests.

### Commit Message Format
We use the [Conventional Commits](https://www.conventionalcommits.org/) specification.
-   **Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`.
-   **Example**: `fix(era5): resolve incorrect file path in download script`

## Pull Request Process

When you submit a pull request, please fill out the provided template. The review process is as follows:
1.  **Automated Checks**: A Continuous Integration (CI) pipeline will automatically run tests.
2.  **Code Review**: At least one maintainer will review your changes for correctness, style, and clarity.
3.  **Discussion**: We will provide feedback and address any questions in the pull request thread.
4.  **Approval & Merge**: Once approved, a maintainer will merge your changes into the main branch.

## License

By contributing to this project, you agree that your contributions will be licensed under its MIT License.

---

Thank you again for your interest in making this project better!