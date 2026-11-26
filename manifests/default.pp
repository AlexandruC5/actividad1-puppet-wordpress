notify { 'Puppet funcionando desde Vagrant': }
include apache
include php
file { '/var/www/wordpress/info.php':
  ensure => absent,
}
