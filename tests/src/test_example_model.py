import numpy as np
import pandas as pd


class DummyModel:
    def predict(self, data):
        return np.sum(data, axis=1)


def test_dummy_model_prediction():
    model = DummyModel()
    input_data = np.array([[1, 2, 3], [4, 5, 6]])
    expected_output = np.array([6, 15])
    assert np.array_equal(model.predict(input_data), expected_output)


def test_data_validation_numeric():
    data = pd.DataFrame({"col1": [1, 2], "col2": [3, 4]})
    assert all(data.apply(pd.api.types.is_numeric_dtype))

    non_numeric_data = pd.DataFrame({"col1": [1, "a"], "col2": [3, 4]})
    assert not all(non_numeric_data.apply(pd.api.types.is_numeric_dtype))


def test_model_performance_threshold():
    model = DummyModel()
    test_data = np.array([[1, 1, 1], [10, 10, 10]])
    predictions = model.predict(test_data)
    assert predictions[0] < 5
    assert predictions[1] > 20 