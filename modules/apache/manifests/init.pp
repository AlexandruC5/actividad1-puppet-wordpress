class apache (
  String $document_root = '/var/www/wordpress',
) {

  exec { 'apt-update':
    command => '/usr/bin/apt-get update',
  }

  # Antes de instalar cualquier paquete, actualizar el índice
  Exec['apt-update'] -> Package <| |>

  package { 'apache2':
    ensure => installed,
  }

  service { 'apache2':
    ensure  => running,
    enable  => true,
    require => Package['apache2'],
  }

  file { $document_root:
    ensure  => directory,          
    owner   => 'www-data',
    group   => 'www-data',
    require => Package['apache2'],
  }

  file { '/etc/apache2/sites-enabled/000-default.conf':
    ensure  => absent,          
    require => Package['apache2'],
    notify  => Service['apache2'],
  }

   file { '/etc/apache2/sites-available/wordpress.conf':
    content => template('apache/wordpress.conf.erb'),
    require => Package['apache2'],
  }

  file { '/etc/apache2/sites-enabled/wordpress.conf':
  ensure  => link,          
  target  => "/etc/apache2/sites-available/wordpress.conf",
  require => File['/etc/apache2/sites-available/wordpress.conf'],
  notify  => Service['apache2'],
  }

    file { "${document_root}/index.html":
    ensure  => present,
    source  => 'puppet:///modules/apache/index.html',
    require => File[$document_root],
    notify  => Service['apache2'],
  }



}