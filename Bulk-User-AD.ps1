# ===================================================================
# Active Directory Bulk User Creation Script
# Author: Sina Farangi
# Description: This script creates multiple AD users from a CSV file
# ===================================================================

# Import Active Directory module for running AD cmdlets
Import-Module activedirectory

# Store the data from bulkusers.csv in the $ADUsers variable
$ADUsers = Import-csv "C:\Users\Administrator\Desktop\Bulk Users\bulkusers.csv"

# Loop through each row containing user details in the CSV file
foreach ($User in $ADUsers) {
    
    # Read user data from each field in each row and assign the data to variables
    
    $Username       = $User.username
    $Password       = $User.password
    $Firstname      = $User.firstname
    $Lastname       = $User.lastname
    $OU             = $User.ou           # This field refers to the OU the user account is to be created in
    $email          = $User.email
    $streetaddress  = $User.streetaddress
    $city           = $User.city
    $zipcode        = $User.zipcode
    $state          = $User.state
    $country        = $User.country
    $telephone      = $User.telephone
    $jobtitle       = $User.jobtitle
    $company        = $User.company
    $department     = $User.department

    # Display information about the user being processed
    Write-Host "Processing user: $Username ($Firstname $Lastname)" -ForegroundColor Yellow
    
    # Check to see if the user already exists in AD
    try {
        $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$Username'" -ErrorAction SilentlyContinue
        
        if ($ExistingUser) {
            # If user exists, give a warning
            Write-Warning "A user account with username '$Username' already exists in Active Directory."
            Write-Host "Skipping creation for user: $Username" -ForegroundColor Red
        }
        else {
            # User does not exist, proceed to create the new user account
            
            Write-Host "Creating new user account for: $Username" -ForegroundColor Green
            
            # Account will be created in the OU provided by the $OU variable read from the CSV file
            New-ADUser `
                -SamAccountName $Username `
                -UserPrincipalName "$Username@philia.lan" `
                -Name "$Firstname $Lastname" `
                -GivenName $Firstname `
                -Surname $Lastname `
                -Enabled $True `
                -DisplayName "$Firstname $Lastname" `
                -Path $OU `
                -City $city `
                -Company $company `
                -State $state `
                -StreetAddress $streetaddress `
                -OfficePhone $telephone `
                -EmailAddress $email `
                -Title $jobtitle `
                -Department $department `
                -AccountPassword (ConvertTo-SecureString $Password -AsPlainText -Force) `
                -ChangePasswordAtLogon $True
            
            # Display success message
            Write-Host "Successfully created user account: $Username" -ForegroundColor Green
        }
    }
    catch {
        # Error handling
        Write-Error "An error occurred while processing user '$Username': $($_.Exception.Message)"
    }
    
    # Separator line between users
    Write-Host "----------------------------------------" -ForegroundColor Gray
}

# Display script completion message
Write-Host "Bulk user creation process completed!" -ForegroundColor Cyan