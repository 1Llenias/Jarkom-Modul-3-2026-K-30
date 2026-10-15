#!/bin/bash
ls -l /var/cache/bind/
dig @127.0.0.1 jujutsu.K30.com SOA +short
dig @127.0.0.1 test.jujutsu.K30.com +short