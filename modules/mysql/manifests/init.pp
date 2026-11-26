class mysql (
  String $db_name,
  String $db_user,
  String $db_password,
) {

  package { 'mysql-server':
    ensure => installed,
  }

  service { 'mysql':
    ensure  => running,
    enable  => true,
    require => Package['mysql-server'],
  }

  file { '/root/wordpress-db.sql':
    ensure  => file,
    owner   => 'root',
    mode    => '0600',
    content => template('mysql/wordpress-db.sql.erb'),
  }

  exec { 'create-wordpress-db':
    command  => 'mysql -u root < /root/wordpress-db.sql',
    unless   => "mysql -u ${db_user} -p'${db_password}' -e 'USE ${db_name}'",
    provider => shell,
    require  => [ File['/root/wordpress-db.sql'], Service['mysql'] ],
  }
}