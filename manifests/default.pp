notify { 'Puppet funcionando desde Vagrant': }

$db_name = 'wordpress'
$db_user = 'wpuser'
$db_password = 'test12345'


include apache
include php
file { '/var/www/wordpress/info.php':
  ensure => absent,
}

class { 'mysql':
  db_name     => $db_name,
  db_user     => $db_user,
  db_password => $db_password,
}

Class['php'] -> Class['mysql']

class { 'wordpress':
  db_name     => $db_name,
  db_user     => $db_user,
  db_password => $db_password,
}
Class['mysql'] -> Class['wordpress']