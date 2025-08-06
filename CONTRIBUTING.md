# Contributing to Climate Scenario Replayer

Thank you for your interest in contributing to the Climate Scenario Replayer project! This document provides guidelines and information for contributors.

## How to Contribute

We welcome contributions from the climate science community! Here are the main ways you can contribute:

### Report Bugs

- **GitHub Issues**: Use the [Issues](https://github.com/yourusername/climate-scenario-replayer/issues) page
- **Bug Report Template**: Fill out the bug report template with:
  - Clear description of the problem
  - Steps to reproduce
  - Expected vs actual behavior
  - System information (OS, Python version, CDO version)
  - Error messages and logs

### Suggest Enhancements

- **Feature Requests**: Use the [Issues](https://github.com/yourusername/climate-scenario-replayer/issues) page
- **Enhancement Template**: Include:
  - Clear description of the proposed feature
  - Use cases and benefits
  - Implementation suggestions (if any)
  - Priority level

### Submit Code Changes

- **Pull Requests**: Submit code changes via [Pull Requests](https://github.com/yourusername/climate-scenario-replayer/pulls)
- **Code Review**: All changes require review before merging
- **Testing**: Ensure your changes pass all tests

### Improve Documentation

- **Documentation Updates**: Help improve README files, guides, and comments
- **Translation**: Help translate documentation to other languages
- **Examples**: Add more examples and use cases

## Development Setup

### Prerequisites

1. **Fork the Repository**: Click "Fork" on GitHub
2. **Clone Your Fork**: 
   ```bash
   git clone https://github.com/yourusername/climate-scenario-replayer.git
   cd climate-scenario-replayer
   ```
3. **Set Up Development Environment**:
   ```bash
   # Install dependencies (see INSTALL.md)
   ./install.sh
   
   # Set up pre-commit hooks
   pip install pre-commit
   pre-commit install
   ```

### Development Workflow

1. **Create a Feature Branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make Your Changes**:
   - Follow coding standards (see below)
   - Add tests for new functionality
   - Update documentation as needed

3. **Test Your Changes**:
   ```bash
   # Run tests
   ./run_tests.sh
   
   # Check code style
   ./check_style.sh
   ```

4. **Commit Your Changes**:
   ```bash
   git add .
   git commit -m "feat: add new feature description"
   ```

5. **Push and Create Pull Request**:
   ```bash
   git push origin feature/your-feature-name
   ```

## Coding Standards

### General Guidelines

- **Code Style**: Follow PEP 8 for Python code
- **Comments**: Write clear, descriptive comments
- **Documentation**: Update relevant documentation
- **Testing**: Add tests for new functionality

### File Naming Conventions

- **Python Files**: `snake_case.py`
- **Shell Scripts**: `snake_case.sh`
- **Configuration Files**: `config_*.sh`
- **Documentation**: `README.md`, `*.md`

### Commit Message Format

Use conventional commit format:

```
type(scope): description

[optional body]

[optional footer]
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

Examples:
```
feat(pipeline): add new delta calculation method
fix(era5): resolve file path issue in download script
docs(readme): update installation instructions
```

### Code Documentation

#### Python Code
```python
def calculate_delta(historical_data, future_data):
    """
    Calculate climate change delta between historical and future periods.
    
    Args:
        historical_data (xarray.Dataset): Historical climate data
        future_data (xarray.Dataset): Future climate data
        
    Returns:
        xarray.Dataset: Climate change delta
        
    Raises:
        ValueError: If input data has incompatible dimensions
    """
    # Implementation here
    pass
```

#### Shell Scripts
```bash
#!/bin/bash
# Author: Your Name
# Date: 2024-01-01
# Description: Brief description of what this script does
# Usage: ./script_name.sh [options]

set -euo pipefail  # Exit on error, undefined vars, pipe failures
```

## Testing Guidelines

### Running Tests

```bash
# Run all tests
./run_tests.sh

# Run specific test suite
python -m pytest tests/test_pipeline.py

# Run with coverage
python -m pytest --cov=PGW4ERA5 tests/
```

### Writing Tests

- **Test Structure**: Use pytest framework
- **Test Naming**: `test_function_name.py`
- **Coverage**: Aim for >80% code coverage
- **Mocking**: Use mocks for external dependencies

Example test:
```python
import pytest
from PGW4ERA5.functions import calculate_delta

def test_calculate_delta_basic():
    """Test basic delta calculation functionality."""
    # Arrange
    hist_data = create_test_historical_data()
    fut_data = create_test_future_data()
    
    # Act
    result = calculate_delta(hist_data, fut_data)
    
    # Assert
    assert result is not None
    assert 'delta' in result.variables
```

## Documentation Standards

### README Files

- **Structure**: Use clear headings and sections
- **Examples**: Include practical examples
- **Links**: Link to related documentation
- **Badges**: Include relevant badges (build status, version, etc.)

### Code Comments

- **Purpose**: Explain why, not what
- **Complexity**: Comment complex algorithms
- **Assumptions**: Document assumptions and limitations
- **Updates**: Keep comments up to date with code

## Pull Request Process

### Before Submitting

1. **Test Locally**: Ensure all tests pass
2. **Check Style**: Run code style checks
3. **Update Documentation**: Update relevant docs
4. **Squash Commits**: Combine related commits

### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Code refactoring
- [ ] Test addition/update

## Testing
- [ ] All tests pass
- [ ] New tests added for new functionality
- [ ] Manual testing completed

## Documentation
- [ ] README updated
- [ ] Code comments added/updated
- [ ] API documentation updated

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] No breaking changes (or documented)
```

### Review Process

1. **Automated Checks**: CI/CD pipeline runs tests
2. **Code Review**: At least one maintainer reviews
3. **Discussion**: Address feedback and questions
4. **Approval**: Maintainer approves and merges

## Issue Labels

We use the following labels to categorize issues:

- `bug`: Something isn't working
- `enhancement`: New feature or request
- `documentation`: Improvements to documentation
- `good first issue`: Good for newcomers
- `help wanted`: Extra attention needed
- `priority: high`: High priority issues
- `priority: low`: Low priority issues

## Getting Help

### Communication Channels

- **GitHub Issues**: For bugs and feature requests
- **GitHub Discussions**: For questions and general discussion
- **Email**: For sensitive or private matters

### Asking Questions

When asking questions, please include:

1. **Context**: What you're trying to accomplish
2. **Environment**: Your system setup
3. **Error Messages**: Full error output
4. **Steps Taken**: What you've already tried

## Areas for Contribution

### High Priority

- **Performance Optimization**: Improve processing speed
- **Error Handling**: Better error messages and recovery
- **Testing**: Increase test coverage
- **Documentation**: Improve user guides

### Medium Priority

- **New Features**: Additional climate scenarios
- **Integration**: Support for more regional models
- **Visualization**: Add plotting and analysis tools
- **Validation**: Enhanced validation methods

### Low Priority

- **Code Refactoring**: Improve code structure
- **Style Improvements**: Code formatting and organization
- **Examples**: More use case examples

## License

By contributing to this project, you agree that your contributions will be licensed under the same license as the project (MIT License).

## Recognition

Contributors will be recognized in:

- **README.md**: List of contributors
- **Release Notes**: Credit for significant contributions
- **Documentation**: Attribution for major features

---

Thank you for contributing to the Climate Scenario Replayer project! Your contributions help advance climate science research and make this tool more accessible to the community. 