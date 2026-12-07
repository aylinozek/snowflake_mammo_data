#### Important Observations
- Age: the mean_age of **benign** cases is **49.7** while the mean_age of **malignant** cases is **62.3**
- Age: the malignancy percentage increases with the increasing age range
- Shape: The percentage of malignant cases in shape=irregular is 32.4 pts more than the overall malignant cases percentage. **78.8%** of the shape = irregular cases are malignant.
- Margin: all the margin types except 'circumscribed' have more than 60% malignancy rate with 'spiculated' being the highest (**83.8%**)

|FEATURE | VALUE | N_CASES | MALIGNANT_PCT | 
| --- | --- | --- | --- | 
|margin | spiculated | 136 | 83.8 | 
|shape | irregular | 400 | 78.8 | 
|margin | ill-defined | 280 | 68.2 | 
|margin | obscured | 116 | 62.9 | 
|margin | microlobulated | 24 | 62.5 | 

**Bias Control**

|GRP | N | N_MALIGNANT | MALIGNANT_PCT | 
| --- | --- | --- | --- | 
|kept(model A) | 831 | 403 | 48.5
|dropped | 130 | 42 | 32.3