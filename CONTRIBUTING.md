# Contributing to Smart Alarm ⏰

We welcome contributions to the **Smart Alarm** project. Please review this guide before submitting issues, fixes, or new features.

---

## 1. Code Style and Conventions

### Formatting
Always format your code using the official Flutter style formatter before committing:
```bash
flutter format .
```

### Static Analysis
Ensure there are no analyzer warnings or errors in your codebase:
```bash
flutter analyze
```
Our `analysis_options.yaml` uses a strict set of rules. Clean architecture patterns require type definitions on all public APIs and generic types.

---

## 2. Git Workflow

### Branch Naming Conventions
- New features: `feature/your-feature-name`
- Bug fixes: `bugfix/issue-description`
- Documentation edits: `docs/doc-topic`
- Hotfixes: `hotfix/urgent-bug-description`

### Commits
- Use descriptive commit messages starting with a verb (e.g. `feat: add notification action for snooze`).
- Keep commit history clean and concise.

---

## 3. Pull Request Guidelines

1. **Keep PRs focused**: Each PR should address a single ticket or bug.
2. **Write tests**: Add widget or unit tests for any new business logic or widgets.
3. **Verify locally**: Make sure that `flutter analyze` and `flutter test` both pass cleanly before submitting the PR.
4. **Update docs**: Update the relevant markdown files (e.g. `ARCHITECTURE.md` or `API_AND_DATABASE.md`) if your changes modify the data model or sync flow.
