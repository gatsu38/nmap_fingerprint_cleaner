#!/bin/bash

working_file=`echo $1`_copy
cp $1 $working_file


# used to replace hex values with their printable characters
replace_hex_printable() {
    local input="$1"
    local result="$input"

    # Find all \xNN patterns in the string
    while [[ "$result" =~ \\x([0-9a-fA-F]{2}) ]]; do
        local hex="${BASH_REMATCH[1]}"
        local dec=$((16#$hex))

        # Check if the character is printable ASCII (0x20 to 0x7E)
        if (( dec >= 32 && dec <= 126 )); then
            local char
            char=$(printf "\\x$hex")
            # Replace the first occurrence of \xNN with the actual character
            result="${result/\\x$hex/$char}"
        else
            # Not printable — skip it by temporarily replacing to avoid infinite loop
            result="${result/\\x$hex/__SKIP_${hex}__}"
        fi
    done

    # Restore skipped (non-printable) hex sequences
    while [[ "$result" =~ __SKIP_([0-9a-fA-F]{2})__ ]]; do
        local hex="${BASH_REMATCH[1]}"
        result="${result/__SKIP_${hex}__/\\x$hex}"
    done

    echo "$result"
}


#removes SF: and OS: at the beginning of each lane
sed -E -i 's/^(SF|OS)://g' $working_file \

#removes all the new lines
sed -i ':a;N;$!ba;s/\n//g' $working_file

#creates the new new-lines
sed -i -E 's/(;|SF-)/\n/g' $working_file

#creates new lines between nmap tests
sed -i 's/%r(/\n\n(/g' $working_file

#removes useless escaped new lines and return carrier
sed -i -E 's/(\\r|\\n)//g' $working_file

cp $working_file /tmp/temporary_fingerprint_cleaner_copy

while IFS= read -r line; do
    replace_hex_printable "$line"
done < /tmp/temporary_fingerprint_cleaner_copy >$working_file

rm /tmp/temporary_fingerprint_cleaner_copy
