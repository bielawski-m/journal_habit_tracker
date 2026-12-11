// ignore_for_file: unused_element

import 'dart:math';

class KernelDensityEstimation {
  double _gaussianKernel(double x) {
    return (exp(-pow(x, 2) / 2)) / sqrt(2 * pi);
  }

  double _standardDeviation(List<int> numList) {
    int numListSum = 0;
    for (int i = 0; i < numList.length; i++) {
      numListSum += numList[i];
    }
    double numListMean = numListSum / numList.length;

    double standardDeviationNumerator = 0;
    for (int i = 0; i < numList.length; i++) {
      standardDeviationNumerator += pow(numList[i] - numListMean, 2);
    }

    return sqrt(standardDeviationNumerator / numList.length);
  }

  double _silvermansRuleOfThumb(double standardDeviation, int n) {
    return (1.06 * standardDeviation * pow(n, -0.2));
  }

  // https://www.youtube.com/watch?v=6sGOMbC5xdE -> explains it all simply, making the other one easily understandable
  // https://towardsdatascience.com/kernel-density-estimation-explained-step-by-step-7cc5b5bc4517/ -> shows a step-by-step guide on implementing a KDE
  List<double> KDEcalculate(List<int> values) {
    final n = values.length;
    // final standardDeviation = _standardDeviation(values);
    // final h = _silvermansRuleOfThumb(standardDeviation, n);
    //-> testing with silverman's rule of thumb made me find it oversmoothes heavily, leading to me instead switching to a far softer bandwidth from trial-and-error testing.
    //-> this also means that the code for standard deviation is not used.
    final h = 90;

    const minutesInAWeek = 10080;

    List<double> KDE = List.filled(minutesInAWeek, 0);

    for (int i = 0; i < values.length; i++) {
      for (int j = 0; j < KDE.length; j++) {
        KDE[j] += _gaussianKernel((j - values[i]) / h);
      }
    }

    for (int i = 0; i < KDE.length; i++) {
      KDE[i] /= (n * h);
    }

    return KDE;
  }
}
