{
  pkgs,
  ...
}:

{
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users = {
    groups = {
      libvirtd.members = [ "nix-worker" ];
      nix-worker = {
        members = [ "nix-worker" ];
        name = "nix-worker";
      };
    };
    users.nix-worker = {
      openssh.authorizedKeys.keys = [
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDFERetvM3uRA0XcJKjfUbkHRQymp3L68Fuy6cYEWIXm3k4o/ht/EWPadHL3uVdDCRRs7BaPDyHZZXD2GuHn88CozLOOkCdVuWwX57sQIahJDYrPs5u17ALYSIThuUnQImErP0PzkIro177OE5yMQHvkFTXLZg3xz2/6WT1BFpgvVBgmt3d946uahCBSaIKn7P1xKpfPIcOGalOxYY/K15sCbvxKxJV2b0sBOgZI/oVUlXOE4juhx6cm2ZMSqHbiri2+F2Qj85pwOl4tIf6XdiTxAO3UB2XPzZpy9j04hkKlU1liM+4Yp0tDjPmH/+UViGKIgjwE0kNMbQBhOtEUgNP42aNzd9KcP3LLW8znBKusR8B4s6CVRMot1yr3TAHlGhNw9wn1PhKMTd0gy1ab2gwQavJw5UeIAfaC2NvythX4RnqrKx5TIFhUw9BNgATc6KdNcHfXRPL8edXThM+v2yb9S/6OTdaJJr3G6MTKQfJcJ45PnSmy6C3EfYLWrhemG/V3FjdOafdc7AghdhJg3Qxko4vO2VysTOi2a/hB08dvgvCfLAj7mplr2DEK/6mduhqKJIPGMmOGctYv6mFw9lWA1Bjo28y6gzRap6Tc+wY5mt6Wv7HryEfs16TEKwRMtKZ3wksBDI0q7ztrLI3snxIgEoNg+Fatt0hxIGR+KO6JQ== axiom@Virgo"
      ];
      useDefaultShell = true;
      isSystemUser = true;
      description = "nix-worker";
      group = "nix-worker";
      extraGroups = [
        "sshuser"
      ];
    };
  };
}
