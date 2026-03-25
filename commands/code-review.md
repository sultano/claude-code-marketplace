---
description: Review changed code with senior engineer standards
---

Use `git status` to identify changed files, then thoroughly review all modified code.

Review the code as if a senior engineer wrote it without over engineering and ensuring it follows these principles:

- **SOLID**: Single responsibility, Open/closed, Liskov substitution, Interface segregation, Dependency inversion
- **DRY**: Don't repeat yourself - eliminate code duplication
- **KISS**: Keep it simple, stupid - avoid unnecessary complexity
- **YAGNI**: You aren't gonna need it - don't add functionality until needed

Check for:

1. Code quality and adherence to SOLID, DRY, KISS, YAGNI principles
2. Potential bugs, edge cases, and error handling
3. Type safety and proper TypeScript usage
4. Performance issues or unnecessary computations
5. Security vulnerabilities
6. Consistency with project architecture and patterns
7. Missing tests or test coverage gaps
8. Documentation and code clarity

Provide specific, actionable feedback with file paths and line numbers. Focus on meaningful improvements, not over-engineering.
