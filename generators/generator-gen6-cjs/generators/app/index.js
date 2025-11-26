const Generator = require('yeoman-generator');

class AppGen extends Generator {
  writing() {
    this.log('Hello from legacy CJS generator!');
  }
}

module.exports = AppGen;
module.exports.default = AppGen; // <-- makes it compatible with Yeoman 6
