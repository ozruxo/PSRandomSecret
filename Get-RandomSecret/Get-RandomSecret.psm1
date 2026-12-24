<#
.SYNOPSIS
Generate a random string of characters within a secret length of 4 and 32.

.DESCRIPTION
Generate a random string of characters within a secret length of 4 and 32.

.PARAMETER Easy
Combine both sets to make a complex password.

.PARAMETER RandomString
(Set 1) Specify this switch to generate a string of random characters.

.PARAMETER SecretLength
(Set 1) Specify the number of characters you would like returned. Must be between 4 and 32.

.PARAMETER ObjectCount
(Set 2) Specify the number of random objects to return. Please note, some object may be more than one string.

.PARAMETER RandomObjects
(Set 2) Specify this switch to gernerate a string of random objects.

.PARAMETER Spaces
(Set 2) Specify if spaces should be included in the output of the string.

.PARAMETER SafeCharaters
Use characters the are safer for different keyboard types and/or harder to make mistakes in identifying the character. Reference: https://www.grc.com/ppp.htm

.PARAMETER JSONPath
Specify the path to where the json files can be found. This is for both URI and folder. Default is a folder path

.PARAMETER SourceJSON
Folder or URI. Specify if you want the script to pull json data from a URI or local files. Default is local files (Folder).

.EXAMPLE
Get-RandomSecret -Easy

.EXAMPLE
Get-RandomSecret -RandomString

.EXAMPLE
Get-RandomSecret -RandomString -SecretLength 8

.EXAMPLE
Get-RandomSecret -RandomObjects

.EXAMPLE
Get-RandomSecret -RandomObjects -ObjectCount 5 -Spaces No

.EXAMPLE
Get-RandomSecret -RandomObjects -Verbose

.NOTES
Any improvements welcome.
#>

function Get-RandomSecret {
    param (
        [Parameter(ParameterSetName='Easy')]
        [Switch]$Easy,
        [Parameter(ParameterSetName='Random')]
        [Switch]$RandomString,
        [Parameter(ParameterSetName='Random')]
        [ValidateRange(4,[int]::MaxValue)]
        [Int32]$SecretLength=12,
        [Parameter(ParameterSetName='Words')]
        [ValidateRange(1,[int]::MaxValue)]
        [Int32]$ObjectCount=4,
        [Parameter(ParameterSetName='Words')]
        [Switch]$RandomObjects,
        [Parameter(ParameterSetName='Words')]
        [ValidateSet("Yes","No")]
        [String]$Spaces="Yes",
        [Switch]$SafeCharacters,
        [String]$JSONPath=(Split-Path $PSCommandPath) + "\json",
        [String]$SourceJSON="Folder"
    )

    #region INITIAL SETUP

        $i = 0
        $Progress  = "' ","⠁ ","⠂ ","⠄ ","⡀ ","⢀ ","⠠ ","⠐ ","⠈ ","' "
        $ProgCount = $Progress.count

    #endregion

    #region FUNCTIONS

        function Get-RandomCharacters {

            do {
                # Set the character map to generate a secret from
                $Secret = -join ((33..126) | Get-Random -Count $SecretLength | ForEach-Object {[char]$PSItem})

                # Validate secret
                Write-Verbose "Validating Secret"
                $valid = $false; $U = $false; $L = $false; $N = $false; $S = $false
                $TestSecret = $Secret.ToCharArray()
                foreach ($character in $TestSecret){

                    if($character -cmatch "[A-Z]"){$U = $True}
                    if($character -cmatch "[a-z]"){$L = $True}
                    if($character -match "[0-9]"){$N = $True}
                    if($character -match '^.*[\!\@\#\$\%\^\&\*\(\)\`_\+\-\=\[\]\{\}\;\''\:\"\\\|\,\.\<\>\/\?].*$'){$S = $True;}
                }
                if ($U -eq $true -and $L -eq $true -and $N -eq $true -and $S -eq $true){

                    Start-Sleep -Milliseconds 100
                    $valid = $true
                }
                else{

                    Write-Verbose "$Secret not valid"
                    $valid = $false
                }
            }until($valid -eq $true)

            Write-Verbose "Created secret"

            #return the value
            return $Secret
        }

        function Get-Objects {

            # Set Array
            $CallAPI = [System.Collections.ArrayList]::New()

            # List of APIs
            $APIs = 'adjective','adverb','animals','anime','color','conjunction','eggcorns','instrument','month','noun','number','space','verb','strangedictionary', `
            'a_name','b_name','c_name','d_name','e_name','f_name','g_name','h_name','i_name','j_name','k_name','l_name','m_name','n_name','o_name','p_name','q_name','r_name','s_name','t_name','u_name','v_name','w_name','x_name','y_name','z_name'

            # Determine number of JSON files to call
            Switch ($ObjectCount) {
                {$PSItem -eq 1}                       {$NumberofAPIs = 1}
                {$PSItem -eq 2}                       {$NumberofAPIs = 2}
                {$PSItem -eq 3}                       {$NumberofAPIs = 3}
                {$PSItem -eq 4}                       {$NumberofAPIs = 4}
                {$PSItem -ge 5 -and $PSItem -le 9}    {$NumberofAPIs = 5}
                {$PsItem -ge 10 -and $PSItem -lt 100} {$NumberofAPIs = 10}
                default {Write-Host "What are you doing?"; break}
            }

            #Determine what APIs to call
            for ($i = 0; $i -lt $NumberofAPIs; $i++){

                $CallAPI.Add(($APIs | Get-Random)) | Out-Null
            }

            # Loop array until object count reached
            $LoopInt = 0
            do{
                foreach ($API in $CallAPI){

                    Write-Verbose "API: $API"
                    # Break loop once equal to $ObjectCount
                    if ($LoopInt -eq $ObjectCount){

                        Write-Verbose "Break"
                        break
                    }

                    # Get from directory or URI
                    if ($SourceJSON -eq 'URI'){

                        if (Get-Variable -Name $API -ErrorAction SilentlyContinue){

                            Write-Verbose "Already Set: $API"
                        }
                        else {

                            # Create new variable and add to array
                            New-Variable -Name $API -Value (Invoke-RestMethod -Uri "$JSONPath/$API.json")
                            Write-Verbose "New Var: $API"
                        }
                    }
                    if ($SourceJSON -eq 'Folder'){

                        if (Get-Variable -Name $API -ErrorAction SilentlyContinue){

                            Write-Verbose "Already Set: $API"
                        }
                        else {

                            # Create new variable
                            New-Variable -Name $API -Value (Get-Content "$JSONPath\$API.json" | ConvertFrom-Json)
                            Write-Verbose "New Var: $API"
                        }
                    }

                    # Define variable
                    $GetJSON = (Get-Variable $API).Value

                    # Determmine the properties for dot notation
                    $PropertiesNames = ($GetJSON | Get-Member | Where-Object {$PSItem.MemberType -eq 'NoteProperty'}).Name

                    # Randomly select objects from API
                    $GetObjects = $GetJSON.($PropertiesNames | Get-Random)

                    # Put string together
                    if($LoopInt -eq 0){
                        
                        $Secret = $GetObjects | Get-Random
                        Write-Verbose "$LoopInt : $Secret"
                    }
                    else{
                        
                        $Secret = "$Secret " + ($GetObjects | Get-Random)
                        Write-Verbose "$LoopInt : $Secret"
                    }

                    if($Spaces -eq 'No'){

                        $Secret = $Secret.Replace(' ','')
                    }

                    $LoopInt++
                }

            }until($LoopInt -eq $ObjectCount)

            return $Secret.Trim()
        }

        function Confirm-Safe {

            param(
            [String]$InputChar,
            [Switch]$InputRC,
            [Switch]$InputRO,
            [Switch]$EasyInput
            )

            # https://www.grc.com/ppp.htm
            #!#%+23456789:=?@ABCDEFGHJKLMNPRSTUVWXYZabcdefghijkmnopqrstuvwxyz
            
            do{
                $SafeChar = $true
                Write-Verbose "Splitting string for validation"
                $MakeSafe = $InputChar.ToCharArray()
                foreach($MS in $MakeSafe){

                    if($MS -cmatch '^.*[\$\^\&\*\(\)\`_\-\[\]\{\}\;\''\"\\\|\,\.\<\>\/\~IOQl].*$' ){

                        Write-Verbose "Character not valid : $MS"
                        $SafeChar = $false
                    }
                }

                if($SafeChar -eq $false){

                    if($InputRC){
                    
                        Write-Verbose "Getting new random characters"
                        $InputChar = Get-RandomCharacters
                    }
                    elseif($InputRO){

                        Write-Verbose "Getting new random objects"
                        $InputChar = Get-Objects
                    }
                    elseif($EasyInput){

                        Write-Verbose "Easy is being difficult"
                        $One = Get-RandomCharacters
                        $Two = Get-Objects
                        $TwoMidIndex = $Two.IndexOf(" ",1)
                        $TwoLength = $Two.Length
                        $EndOfSecondIndex = $TwoLength - ($TwoMidIndex + 1)
                        $InputChar = $one[0] + $Two.Substring(1,($TwoMidIndex - 1)) + $One[1] + $Two.Substring(($TwoMidIndex + 1), $EndOfSecondIndex) + $One[2] + $One[3]
                    }
                    else{

                        return
                    }

                    if($PSCmdlet.MyInvocation.BoundParameters["Verbose"].IsPresent){

                        # Skip printing custom progress
                    }
                    else{

                        Write-Host -NoNewline "`r$($Progress[$i])"
                        if($i -lt ($ProgCount-1)){
                            $i = 0
                        }
                        else{
                            $i++
                        }
                    }
                }
                else{

                    Write-Verbose "Password has safe characters"
                    $SafeChar = $true
                }
            }until($SafeChar -eq $true)
            
            Write-Host "`0"

            return $InputChar
        }

    #endregion

    #region SCRIPT

        if($RandomString){

            $ReturnedSecret = Get-RandomCharacters
            if($SafeCharacters){
                
                Write-Output "`0"
                Confirm-Safe -InputChar $ReturnedSecret -InputRC
                Write-Output "`0"
            }
            else{
            
                Write-Output "`0"
                $ReturnedSecret
                Write-Output "`0"
            }
        }
        if($RandomObjects){

            $ReturnedSecret = Get-Objects
            if($SafeCharacters){

                Write-Output "`0"
                Confirm-Safe -InputChar $ReturnedSecret -InputRO
                Write-Output "`0"
            }
            else{
                
                Write-Output "`0"
                $ReturnedSecret
                Write-Output "`0"
            }
        }
        if ($Easy){

            $SecretLength     = 4
            $ObjectCount      = 2
            $Spaces           = 'Yes'
            $One              = Get-RandomCharacters
            $Two              = Get-Objects
            $TwoMidIndex      = $Two.IndexOf(" ",1)
            $TwoLength        = $Two.Length
            $EndOfSecondIndex = $TwoLength - ($TwoMidIndex + 1)
            $Rewrite          = $one[0] + $Two.Substring(1,($TwoMidIndex - 1)) + $One[1] + $Two.Substring(($TwoMidIndex + 1), $EndOfSecondIndex) + $One[2] + $One[3]

            if($SafeCharacters){

                Write-Output "`0"
                Confirm-Safe -InputChar $Rewrite -EasyInput
                Write-Output "`0"
            }
            else{
                
                Write-Output "`0"
                $Rewrite
                Write-Output "`0"
            }
        }

    #endregion

}