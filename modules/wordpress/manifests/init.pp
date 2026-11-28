class wordpress (
  String $document_root = '/var/www/wordpress',
  String $db_name,
  String $db_user,
  String $db_password,
) {

  package { ['curl', 'unzip']:
    ensure => installed,
  }

  exec { 'descargar-wordpress':
    command  => 'curl -fsSL -o /tmp/wordpress.tar.gz https://wordpress.org/latest.tar.gz',
    path     => ['/usr/bin', '/bin'],
    creates  => '/tmp/wordpress.tar.gz',         
    require  => Package['curl'],
  }


  exec { 'extraer-wordpress':
    command => "tar -xzf /tmp/wordpress.tar.gz -C ${document_root} --strip-components=1",
    path     => ['/usr/bin', '/bin'],
    creates => "${document_root}/wp-settings.php",  
    require  => [Exec['descargar-wordpress'], Class['apache']], 
  }

  exec { 'permisos-wordpress':
  command     => "chown -R www-data:www-data ${document_root}",
  path        => ['/usr/bin', '/bin'],
  refreshonly => true,
  subscribe   => Exec['extraer-wordpress'],
}

file { "${document_root}/wp-config.php":
  ensure  => file,
  content => template('wordpress/wp-config.php.erb'),  
  owner   => 'www-data',
  group   => 'www-data',
  mode    => '0640',
  require => Exec['extraer-wordpress'],               
}
}