# Google API Services for Django

This module provides comprehensive Google API integration for Django, including Google Sheets and Drive operations.

## Setup

1. **Get Google Service Account Credentials**
   - Go to the [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select an existing one
   - Enable the Google Sheets API and Google Drive API
   - Create a service account and download the JSON credentials file
   - Place the file at `config/credentials/service_account.json`

2. **Configure Environment (Optional)**
   ```bash
   # In your .env file
   GOOGLE_SERVICE_ACCOUNT_FILE=/custom/path/to/service_account.json
   ```
   
   If not set, the client will look for `config/credentials/service_account.json`

3. **Install Dependencies**
   The required Google API packages are already in `pyproject.toml`:
   - `google-api-python-client`
   - `google-auth-httplib2`
   - `google-auth-oauthlib`

## Usage

### Basic API Client

```python
from sheets_integration.services.google_client import (
    get_sheets_service,
    get_drive_service,
    test_google_api_connection
)

# Get Google Sheets service
sheets = get_sheets_service()

# Get Google Drive service  
drive = get_drive_service()

# Test connections
test_results = test_google_api_connection()
```

### Google Drive Operations

```python
from sheets_integration.services.google_drive_service import (
    create_google_sheet,
    find_google_sheet_by_name,
    get_or_create_sheets_folder,
    get_sheet_url_by_id
)

# Create a new Google Sheet
sheet_info = create_google_sheet(
    title="My Data Sheet",
    folder_id="optional_folder_id",
    share_with_emails=["user@example.com"]
)
sheet_id = sheet_info['id']  # Use this with Sheets API

# Find existing sheet by name
sheet_id = find_google_sheet_by_name("My Data Sheet")

# Create/get folder for organization
folder_id = get_or_create_sheets_folder("My Project Sheets")

# Get shareable URL
sheet_url = get_sheet_url_by_id(sheet_id)
```

### Advanced Drive Operations

```python
from sheets_integration.services.google_drive_service import get_drive_service_instance

drive_service = get_drive_service_instance()

# Search for files with advanced criteria
sheets = drive_service.find_google_sheets_by_name(
    name="Monthly Report",
    exact_match=False  # Contains "Monthly Report"
)

# Create folder structure
main_folder_id = drive_service.create_folder("Project Files")
sub_folder = drive_service.create_folder(
    name="Reports",
    parent_folder_id=main_folder_id
)

# Share files with specific permissions
drive_service.share_file_with_emails(
    file_id=sheet_id,
    emails=["team@company.com"],
    role="writer"  # or "reader", "commenter"
)

# List files in a folder
files = drive_service.list_files_in_folder(
    folder_id=main_folder_id,
    mime_type="application/vnd.google-apps.spreadsheet"  # Only sheets
)
```

### Working with Sheets API

Once you have a file ID from the Drive service, use it with the Sheets API:

```python
from sheets_integration.services.google_client import get_sheets_service
from sheets_integration.services.google_drive_service import create_google_sheet

# Create a new sheet
sheet_info = create_google_sheet("Student Data")
sheet_id = sheet_info['id']

# Now use the sheet ID with Sheets API
sheets_service = get_sheets_service()

# Read data
result = sheets_service.spreadsheets().values().get(
    spreadsheetId=sheet_id,
    range='Sheet1!A1:D10'
).execute()
values = result.get('values', [])

# Write data
data = [
    ['Name', 'Email', 'Phone'],
    ['John Doe', 'john@example.com', '555-1234']
]

sheets_service.spreadsheets().values().update(
    spreadsheetId=sheet_id,
    range='Sheet1!A1:C2',
    valueInputOption='RAW',
    body={'values': data}
).execute()
```

## Django Management Commands

### Test Google API Connections
```bash
# Test all connections
python manage.py test_google_apis

# With verbose output
python manage.py test_google_apis --verbose
```

### Test Drive Service
```bash
# Basic test
python manage.py test_drive_service

# Create a test sheet
python manage.py test_drive_service --create-test-sheet

# List existing sheets
python manage.py test_drive_service --list-sheets

# Use custom folder
python manage.py test_drive_service --create-test-sheet --folder-name "My Test Folder"
```

## Common Workflows

### 1. Create Sheet for Data Collection
```python
from sheets_integration.services.google_drive_service import (
    create_google_sheet,
    get_or_create_sheets_folder
)

# Organize in folder
folder_id = get_or_create_sheets_folder("Student Registration Data")

# Create sheet with sharing
sheet_info = create_google_sheet(
    title="October 2025 Registrations",
    folder_id=folder_id,
    share_with_emails=["admin@school.com", "teacher@school.com"]
)

print(f"Sheet created: {sheet_info['url']}")
print(f"File ID for API use: {sheet_info['id']}")
```

### 2. Find or Create Sheet Pattern
```python
from sheets_integration.services.google_drive_service import (
    find_google_sheet_by_name,
    create_google_sheet
)

def get_or_create_monthly_report(month_year: str) -> str:
    """Get existing monthly report or create new one."""
    sheet_title = f"Monthly Report - {month_year}"
    
    # Try to find existing
    sheet_id = find_google_sheet_by_name(sheet_title)
    
    if sheet_id:
        print(f"Found existing sheet: {sheet_id}")
        return sheet_id
    
    # Create new one
    sheet_info = create_google_sheet(sheet_title)
    print(f"Created new sheet: {sheet_info['id']}")
    return sheet_info['id']

# Usage
sheet_id = get_or_create_monthly_report("October 2025")
```

### 3. Batch Operations
```python
from sheets_integration.services.google_drive_service import get_drive_service_instance

def setup_project_sheets():
    """Set up multiple sheets for a project."""
    drive_service = get_drive_service_instance()
    
    # Create main folder
    main_folder = get_or_create_sheets_folder("Django Project Data")
    
    # Create multiple sheets
    sheet_names = [
        "User Registrations",
        "Monthly Analytics", 
        "Error Logs",
        "Configuration Data"
    ]
    
    created_sheets = []
    for name in sheet_names:
        sheet_info = create_google_sheet(
            title=name,
            folder_id=main_folder,
            share_with_emails=["team@company.com"]
        )
        created_sheets.append(sheet_info)
        print(f"Created: {name} ({sheet_info['id']})")
    
    return created_sheets
```

## Error Handling

The services handle common errors gracefully:

```python
from googleapiclient.errors import HttpError
from google.auth.exceptions import GoogleAuthError

try:
    sheet_info = create_google_sheet("My Sheet")
except HttpError as e:
    if e.resp.status == 403:
        print("Permission denied - check service account permissions")
    elif e.resp.status == 404:
        print("Resource not found")
    else:
        print(f"API error: {e}")
except GoogleAuthError as e:
    print(f"Authentication error: {e}")
```

## Service Account Permissions

Make sure your service account has the necessary permissions:

1. **For Google Sheets**: Share your spreadsheets with the service account email
2. **For Google Drive**: Share folders/files with the service account email

The service account email is found in your `service_account.json` file under the `client_email` field.

## Files in this Module

- `google_client.py` - Core Google API authentication and client management
- `google_drive_service.py` - Google Drive operations (creating sheets, finding files, folders)
- `drive_examples.py` - Example usage patterns and workflows
- `example_usage.py` - Basic Sheets API examples
- Management commands:
  - `test_google_apis.py` - Test API connections
  - `test_drive_service.py` - Test Drive operations

## Security Notes

- Never commit your `service_account.json` file to version control
- Use environment variables for production deployments
- Rotate service account keys regularly
- Use minimal required scopes (currently: sheets and drive)
- Be cautious with file sharing - always specify exact email addresses