#!/bin/bash
dig @192.226.1.2 www.jujutsu.K30.com CNAME +noall +answer
dig @192.226.1.3 www.jujutsu.K30.com +noall +answer
dig @192.226.1.2 jujutsu.K30.com A +short
dig @192.226.1.2 -x 192.226.1.4 +noall +answer
dig @192.226.1.3 -x 192.226.1.4 +noall +answer
dig @192.226.1.2 google.com +short      # bukti forwarder di utahime
dig @192.226.1.3 google.com +short      # bukti forwarder di shoko
ping -c3 google.com