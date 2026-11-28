class wordpress (
  String $document_root = '/var/www/wordpress',
  String $db_name,
  String $db_user,
  String $db_password,
  String $site_url       = 'http://192.168.56.10',
  String $site_title     = 'Blog de prueba de Alex',
  String $admin_user     = 'admin',
  String $admin_password = 'test12345',
  String $admin_email    = 'test@example.com',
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

  exec { 'instalar-wpcli':
    command => 'curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && chmod +x /usr/local/bin/wp',
    path    => ['/usr/bin', '/bin'],
    creates => '/usr/local/bin/wp',               
    require => Package['curl'],
    provider => shell
  }

    exec { 'instalar-wordpress':
    command     => "wp core install --path=${document_root} --url='${site_url}' --title='${site_title}' --admin_user='${admin_user}' --admin_password='${admin_password}' --admin_email='${admin_email}' --skip-email --allow-root",
    unless      => "wp core is-installed --path=${document_root} --allow-root",           
    path        => ['/usr/local/bin', '/usr/bin', '/bin'],
    environment => ['LANG=C.UTF-8', 'HOME=/root'],
    require     => [Exec['instalar-wpcli'], File["${document_root}/wp-config.php"]],
  }

}