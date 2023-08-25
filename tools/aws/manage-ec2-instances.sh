#!/usr/bin/env bash
set -o nounset
set -o errexit
set -o pipefail

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
ROOT_DIR=$(cd "$SCRIPT_DIR" && cd ../.. && pwd )

USAGE="Usage: $0 [OPTIONS]...

Options:
  -t, --terminate <instance-ids>      Terminates the ec2 instances with the given ids
  -c, --create <yaml-file>            Creates and connects new ec2 instances to a target group
  -p, --profile <profile> (default)   The AWS profile to use to perform the specified actions
  -r, --region <profile> (us-east-1)  The AWS region to use to perform the specified actions
  -h, --help                          Display help for this script"

main() {
    handle_command_line "$@"

    check_prereqs

    # shellcheck disable=SC1091
    source "$ROOT_DIR/tools/general/utiliites.sh"

    if [[ "$FLAGS" == *"t"* ]]; then
        terminate
    fi
    if [[ "$FLAGS" == *"c"* ]]; then
        create
    fi
    if [[ "$FLAGS" == "" ]]; then
        echo "Please run the script with the -t | --terminate or -c | --create flags to"
        echo "Perform any actions."
        exit_invalid
    fi
}

exit_invalid() {
    echo "$USAGE" 1>&2
    exit 1
}

terminate() {
    user_log_message "Terminating Instances"
    for instance_id in "${INSTANCE_IDS[@]}"; do
        echo " - Terminating instance with ID: $instance_id"
        aws ec2 terminate-instances --instance-ids "$instance_id" --no-paginate \
        --no-cli-pager --profile "$PROFILE" --region "$REGION" > /dev/null
    done
    user_log_message "Finished Terminating Instances"
}

create() {
    
    local count target_group_arn tags_length tags_string tags_arr name instanceIDArr

    user_log_message "Creating Instances"
    YAML_CONTENTS="$(yq 'explode(.) | ... comments=""' "$YAML_FILE")" 2> /dev/null ||
    {
    echo "Error: Cannot open file: $YAML_FILE" 1>&2 && exit_invalid
    }

    count=$(echo "$YAML_CONTENTS" | yq '.Count')
    tags_length=$(echo "$YAML_CONTENTS" | yq '.Tags | length')
    tags_string=$(echo "$YAML_CONTENTS" | yq '.Tags' | sed 's+- - +;  - +g' | tr '\n' '.')
    tags_string="${tags_string:1}"
    IFS=';' read -r -a tags_arr <<< "$tags_string"
    

    if [[ $tags_length -ne $count ]]; then
        echo "Error: Expected 'Count' ($count) and length of 'Tags' array ($tags_length) to be equivalent. Exiting now." 1>&2
        exit_invalid
    fi
    target_group_arn=$(echo "$YAML_CONTENTS" | yq '.TargetGroupARN')
    YAML_CONTENTS=$(echo "$YAML_CONTENTS" | yq 'del(.Count)' | yq 'del(.Names)' | yq 'del(.TargetGroupARN)' | yq 'del(.Tags)')
    YAML_CONTENTS="$(echo -e "$YAML_CONTENTS\nMaxCount: 1\nMinCount: 1\nTagSpecifications:\n\
- ResourceType: instance\n  Tags:\n")"
    
    instanceIDArr=()
    # Create the new instances and store their ids in an array
    echo " - Creating instances"
    for tags in "${tags_arr[@]}"; do
        tags="$(echo "$tags" | tr '.' '\n')"
        name="$(echo "$tags" | yq '.[] | select(.Key == "Name")' | yq '.Value')"
        YAML_CONTENTS="$(echo "$YAML_CONTENTS" | grep -v "  - Key:" | grep -v "    Value:")"
        YAML_CONTENTS="$(echo -e "$YAML_CONTENTS\n$tags")"
        echo "   * Creating ec2 instance with name: $name"
        instanceIDArr+=("$(aws ec2 run-instances --cli-input-yaml "$YAML_CONTENTS" \
        --no-paginate --no-cli-pager --profile "$PROFILE" --region "$REGION" \
        | yq '.Instances[0].InstanceId')")
    done
    echo " - Finished creating instances, adding instances to target group"
    # Add the instances to the designated target group
    for (( i=0; i < ${#instanceIDArr[@]}; i++ )); do
        tags="$(echo "${tags_arr[i]}" | tr '.' '\n')"
        name="$(echo "$tags" | yq '.[] | select(.Key == "Name")' | yq '.Value')"
        echo "   * Waiting for $name instance to be running (ID: ${instanceIDArr[i]})"
        aws ec2 wait instance-running --instance-ids "${instanceIDArr[i]}" \
        --profile "$PROFILE" --region "$REGION" 
        echo "   * $name instance is running, adding it to target group"
        aws elbv2 register-targets --target-group-arn "$target_group_arn" \
        --targets "Id=${instanceIDArr[i]}" --profile "$PROFILE" --region "$REGION" 
    done
    echo " - Finished adding instances to target group"
    user_log_message "Finished Creating Instances"

}

check_prereqs() {
    if ! yq --version >& /dev/null; then
        echo "Must install yq to use this script. Please run 'brew install yq' on macOS or"
        echo "go to https://github.com/mikefarah/yq/#install for more info on how to install"
        exit_invalid
    fi
}

handle_command_line() {
    local length args index
    args=("$@")
    if [[ $# -lt 2 ]]; then
        echo "Expected 2+ command line argument but got: $#. Exiting now." 1>&2
        exit_invalid
    fi
    FLAGS=""
    PROFILE="default"
    REGION="us-east-1"
    INSTANCE_IDS=()
    YAML_FILE=""
    index=0
    while [[ $index -lt ${#args[@]} ]]; do
        if [[ "${args[index]}" == "-h" || "${args[index]}" == "--help" ]]; then
            exit_invalid
        elif [[ "${args[index]}" == "-t" || "${args[index]}" == "--terminate" ]]; then
            FLAGS+="t"
            index=$((index+1))
            while [[ $index -lt "${#args[@]}" && "${args[index]:0:1}" != "-" ]]; do
                INSTANCE_IDS+=("${args[index]}")
                index=$((index+1))
            done
        elif [[ "${args[index]}" == "-c" || "${args[index]}" == "--create" ]]; then
            FLAGS+="c"
            index=$((index+1))
            YAML_FILE="${args[index]}"
            length=${#YAML_FILE}
            if [[ "${YAML_FILE:$((length-5)):5}" != ".yaml" && "${YAML_FILE:$((length-4)):4}" != ".yml" ]]; then
                echo "Expected .yaml file as 2nd argument to -c | --create but got: $YAML_FILE" 1>&2
                exit_invalid
            fi
            index=$((index+1))
        elif [[ "${args[index]}" == "-p" || "${args[index]}" == "--profile" ]]; then
            index=$((index+1))
            PROFILE="${args[index]}"
            index=$((index+1))
        elif [[ "${args[index]}" == "-r" || "${args[index]}" == "--region" ]]; then
            index=$((index+1))
            REGION="${args[index]}"
            index=$((index+1))
        else
            echo "Error. Unknown or too many command line arguments (arg: ${args[index]})" 1>&2
            exit_invalid
        fi
    done    
}

main "$@"