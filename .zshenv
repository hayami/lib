##
##  STARTUP/SHUTDOWN FILES
##	Commands are first read from /etc/zshenv.  If the RCS option
##	is  unset within /etc/zshenv, all other initialization files
##	are   skipped.    Otherwise,   commands   are   read    from
##	$ZDOTDIR/.zshenv.   (If  ZDOTDIR  is  unset,  HOME  is  used
##	instead).  If the first character of argument zero passed to
##	the shell is -, or if the -l flag is present, then the shell
##	is assumed to be a login shell, and commands are  read  from
##	/etc/zprofile  and  then  $ZDOTDIR/.zprofile.   Then, if the
##	shell is interactive, commands are read from /etc/zshrc  and
##	then  $ZDOTDIR/.zshrc.   Finally,  if  the  shell is a login
##	shell, /etc/zlogin and $ZDOTDIR/.zlogin are read.
##
##  ~/.zshenv file for zsh(1).
##	This file is sourced on all invocations of the shell.
##	If the -f flag is present or if the NO_RCS option is
##	set within this file, all other initialization files
##	are skipped.
##
##	This file should contain commands to set the command
##	search path, plus other important environment variables.
##	This file should not contain commands that produce
##	output or assume the shell is attached to a tty.
##
##  Global Order:
##	zshenv, zprofile, zshrc, zlogin
##
##  STARTUP File Loading Sequence
##	The assumptions for the figure below are as follows:
##		RCS        = ON
##		GLOBAL_RCS = ON
##	Both options are ON by default in zsh.
##
##              zsh starts
##                  |
##                  v
##             /etc/zshenv
##    (Always read, regardless of RCS)
##                  |
##                  v
##          $ZDOTDIR/.zshenv
##                  |
##                  v
##            Login shell?
##            /          \
##          NO            YES
##          |              |
##          |              v
##          |        /etc/zprofile
##          |              |
##          |              v
##          |      $ZDOTDIR/.zprofile
##          |              |
##          +--------------+
##                  |
##                  v
##         Interactive shell?
##            /          \
##          NO            YES
##          |              |
##          |              v
##          |          /etc/zshrc
##          |              |
##          |              v
##          |        $ZDOTDIR/.zshrc
##          |              |
##          +--------------+
##                  |
##                  v
##            Login shell?
##            /          \
##          NO            YES
##          |              |
##          |              v
##          |         /etc/zlogin
##          |              |
##          |              v
##          |       $ZDOTDIR/.zlogin
##          |              |
##          +--------------+
##                  |
##                  v
##              zsh ready
##

##
##  CAUTION: This files is sourced by /bin/sh (Bourn Shell) in .xsession file.
##

##
##  Pre Hook
##
if [ -r ~/.zshenv-prehook ]; then
    . ~/.zshenv-prehook
fi

##
##  umask
##
umask 022

##
##  PATH
##
PATH=/usr/bin:/bin; export PATH
prefixes="$HOME/sys/local /usr/local"
p=
for dir in \
    $(find -L "$HOME/bin" -maxdepth 1 -type d -print 2> /dev/null | sort) \
    $(for pref in ${=prefixes}; do echo $pref/bin; echo $pref/sbin; done) \
    /snap/bin /usr/bin /usr/sbin /bin /sbin; do
    [ -d "$dir" ] && p="${p}${p:+:}${dir}"
done
PATH="$p"; export PATH
unset p dir prefixes
[[ -o login ]] && _path="$PATH"	# see ~/.zprofile for this _path variable

##
##  Language/Locale
##
LANG=ja_JP.UTF-8
TIME_STYLE=long-iso
export LANG TIME_STYLE

##
##  unset LC_*
##
for v in $(env -0 | tr '\n\0' '.\n' | sed 's/=.*//'); do
    case "$v" in
    LC_*) unset $v ;;
    esac
done
unset v

##
##  Pager
##
PAGER="/usr/bin/env SHELL=/bin/sh less"
LESS="-c -i -M -# 4 -R"
LESSKEY_CONTENT="#command;N next-file;P prev-file;"
export PAGER LESS LESSKEY_CONTENT
for i in lesspipe lesspipe.sh; do
    if which $i > /dev/null 2>&1; then
        LESSOPEN="| $i %s"
        export LESSOPEN
        break
    fi
done
unset v

##
##  Editor
##
EDITOR=vim
export EDITOR

##
##  Insert Homebrew paths into PATH
##
if ret=$(brew --prefix 2> /dev/null); then
    brew_prefix="$ret"
else
    for i in /home/linuxbrew/.linuxbrew /opt/homebrew; do
       if ret=$($i/bin/brew --prefix 2> /dev/null); then
           brew_prefix="$ret"
           break
       fi
    done
fi
unset ret
if [ "$brew_prefix" != "" ]; then
    case "$PATH" in
    *:$brew_prefix/bin:*|$brew_prefix/bin:*|:$brew_prefix/bin)
        ;;
    *)  # Insert ${brew_prefix}/{bin,sbin} into PATH immediately before
        # /snap/bin, /usr/bin, /usr/sbin, or similar whichever comes first.
        old="$IFS"
        IFS=":"
        set -- ${=PATH}
        IFS="$old"
        flag=0; head=""; tail=""
        for i in "$@"; do
            case "$i" in /snap/bin|/usr/bin|/usr/sbin|/bin|/sbin) flag=1;; esac
            if [ $flag -eq 0 ]; then
                head="${head}${i}:"
            else
                tail="${tail}:${i}"
            fi
        done
        PATH="${head}${brew_prefix}/bin:${brew_prefix}/sbin${tail}"
        unset flag head tail
        export PATH
        [[ -o login ]] && _path="$PATH"	# see ~/.zprofile for this _path variable
        ;;
    esac
fi

##
##  Homebrew Enviroment Variables
##
brew_prefix=$(brew --prefix 2> /dev/null)
if [ -n "$brew_prefix" ]; then
    export HOMEBREW_PREFIX="$brew_prefix"
    export HOMEBREW_CELLAR="$brew_prefix/Cellar"
    export HOMEBREW_REPOSITORY="$brew_prefix/Homebrew"
fi
unset brew_prefix

##
##  Others
##
#ftp_proxy="http://proxy.example.jp:8080/"
#http_proxy="http://proxy.example.jp:8080/"
#https_proxy="http://proxy.example.jp:8080/"
#export ftp_proxy http_proxy https_proxy

##
##  Post Hook
##
if [ -r ~/.zshenv-posthook ]; then
    . ~/.zshenv-posthook
fi

##  End of ~/.zshenv
