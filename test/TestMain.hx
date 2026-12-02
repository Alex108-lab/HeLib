import utest.Runner;
import utest.ui.Report;

class TestMain {
	static function main() {
		var runner = new Runner();
		runner.addCase(new tests.TestM());
		runner.addCase(new tests.TestRand());
		runner.addCase(new tests.TestCol());
		runner.addCase(new tests.TestEase());
		runner.addCase(new tests.TestDelayer());
		runner.addCase(new tests.TestCooldown());
		runner.addCase(new tests.TestData());
		runner.addCase(new tests.TestGeom());
		runner.addCase(new tests.TestTinyTween());

		Report.create(runner);
		runner.run();
	}
}
