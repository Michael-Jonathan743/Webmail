#!/bin/bash
set -e

PASSWD_FILE="/etc/dovecot/passwd"
MAIL_ROOT="/var/mail"
VMAIL_HOME="/home/vmail"
VMAIL_USER="vmail"
VMAIL_GROUP="vmail"
SUBFOLDERS=("Sent" "Favorites" "Trash" "Archive" "Junk")

while IFS=: read -r full_user rest; do
    [ -z "$full_user" ] && continue
    case "$full_user" in \#*) continue ;; esac
    [[ "$full_user" != *@* ]] && continue

    domain="${full_user#*@}"
    localpart="${full_user%@*}"
    domain_dir="$MAIL_ROOT/$domain"
    inbox_file="$domain_dir/$localpart"
    user_home="$VMAIL_HOME/$full_user"
    mail_dir="$user_home/mail"

    mkdir -p "$domain_dir" "$mail_dir"
    [ -d "$inbox_file" ] && rm -rf "$inbox_file"
    [ -f "$inbox_file" ] || touch "$inbox_file"

    for sub in "${SUBFOLDERS[@]}"; do
        [ -f "$mail_dir/$sub" ] || touch "$mail_dir/$sub"
    done

    chown -R "$VMAIL_USER:$VMAIL_GROUP" "$domain_dir" "$user_home"
    chmod 755 "$domain_dir" "$user_home" "$mail_dir"
    chmod 660 "$inbox_file" "$mail_dir"/*
done < "$PASSWD_FILE"
