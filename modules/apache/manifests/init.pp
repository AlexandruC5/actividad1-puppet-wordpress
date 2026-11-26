class apache {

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
}