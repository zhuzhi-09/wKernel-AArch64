#!/bin/sh
# What a shell needs from the system: processes, signals, pipes, files. Run by run.ps1, in Alpine's busybox and in Ubuntu.
fails=0
t() { n="$1" want="$2"; shift 2; got=$("$@" 2>&1); if [ "$got" = "$want" ]; then echo "[PASS] $n"; else echo "[FAIL] $n: got <$got> want <$want>"; fails=$((fails + 1)); fi; }
cd /tmp; rm -rf w; mkdir w; cd w
t machine aarch64 uname -m
t pipeline 5050 sh -c 'seq 100 | awk "{s+=\$1} END {print s}"'
t "sort and uniq" "3 a" sh -c 'printf "a\nb\na\na\n" | sort | uniq -c | sort -rn | head -1 | sed "s/^ *//"'
t "exit status" 7 sh -c '(exit 7); echo $?'
t "killed status" 143 sh -c 'sleep 9 & kill $!; wait $!; echo $?'
t "many forks" 40 sh -c 'i=0; while [ $i -lt 40 ]; do (echo x); i=$((i + 1)); done | wc -l | tr -d " "'
t "trap from child" "got usr1" sh -c 'trap "echo got usr1; exit" USR1; (sleep 1; kill -USR1 $$) & while :; do :; done'
t symlink data sh -c 'echo data > f; ln -s f l; cat l'
t "system libraries behind links" ok sh -c 'if [ -x /sbin/apk ]; then apk --version >/dev/null; else apt-get --version >/dev/null; fi && echo ok'
t rename data sh -c 'mv f g; ln -sf g l; cat l'
t "rename a link onto a link" h sh -c 'ln -sf g l; ln -s h m; mv -f m l; readlink l'
t "rename a file onto a link" file sh -c 'echo file > n; mv -f n l; [ -L l ] || cat l; rm l'
t "directories" "./a/b/c" sh -c 'mkdir -p a/b/c; find . -name c; rm -r a'
t "colon in a name" a:b sh -c 'echo > a:b; ls a*; rm a:b'
t "rmdir of a file" "Not a directory" sh -c 'echo > f1; rmdir f1 2>&1 | grep -o "Not a directory"; rm f1'
t append "1 2" sh -c 'echo 1 > x; echo 2 >> x; echo $(cat x)'
t "tar and gzip" hello sh -c 'mkdir d; echo hello > d/f; tar czf d.tgz d; rm -r d; tar xzf d.tgz; cat d/f'
t sha256 "5891b5b522d5df086d0ff0b110fbd9d21bb4fc7163af34d08286a2e846f6be03" sh -c 'echo hello | sha256sum | cut -d" " -f1'
t "own process in /proc" sh sh -c 'cat /proc/$$/comm; true'
cd /; rm -rf /tmp/w
[ $fails = 0 ] && echo "ALL SHELL TESTS PASSED"
