{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  packages = [ pkgs.jdk25 ];
  JAVA_HOME = "${pkgs.jdk25}/lib/openjdk";
}
