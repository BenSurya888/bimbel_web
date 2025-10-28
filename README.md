# bimba_aiueo

## Registration Workflow

The application now provides a composite registration form (Student + Parents + Address) at the route:

```
/register/
```

Upon successful submission user is redirected to:

```
/register/success/
```

### Components
Forms are split using prefixes:

- `student-` fields: student core data (`student_name`, `gender`, `place_of_birth`, `date_of_birth`, `religion`, `phone_number`, `register_source`).
- `parents-` fields: father/mother info and `parents_email`.
- `address-` fields: address info.

### Validation
- Age (3–7 years) enforced via model `Students.clean()`.
- Phone & email validation through model field validators.

### How It Works
`RegistrationComposite` in `apps/signups/forms.py` orchestrates three `ModelForm`s and saves them in an atomic transaction.

### Quick Start (Dev)
```powershell
uv run python manage.py migrate
uv run python manage.py runserver
```
Then open: http://127.0.0.1:8000/register/

### Tests
Use pytest (configured via `pyproject.toml`):
```powershell
uv run pytest -q
```

### Next Ideas
- Add reCAPTCHA / simple honeypot.
- Send confirmation email to `parents_email`.
- Convert composite to a Form Wizard if steps desired.
- Add admin list filters for new related models.
